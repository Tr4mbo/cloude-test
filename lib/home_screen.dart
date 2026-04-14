import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _mostrarPanelAdmin(BuildContext context) {
    final TextEditingController nombreCtrl = TextEditingController();
    final TextEditingController recompensaCtrl = TextEditingController();
    final TextEditingController ubicacionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFE8D3A5),
          shape: RoundedRectangleBorder(
             side: const BorderSide(color: Color(0xFF5A442E), width: 3),
             borderRadius: BorderRadius.circular(4),
          ),
          title: Text('OFICINA DEL SHERIFF', style: GoogleFonts.rye(color: const Color(0xFF2A2015))),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nombre del Forajido',
                    labelStyle: GoogleFonts.specialElite(color: const Color(0xFF5A442E)),
                    focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B0000))),
                  ),
                ),
                TextField(
                  controller: recompensaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Recompensa (\$)',
                    labelStyle: GoogleFonts.specialElite(color: const Color(0xFF5A442E)),
                    focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B0000))),
                  ),
                ),
                TextField(
                  controller: ubicacionCtrl,
                  decoration: InputDecoration(
                    labelText: 'Último Avistamiento en...',
                    labelStyle: GoogleFonts.specialElite(color: const Color(0xFF5A442E)),
                    focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B0000))),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('CANCELAR', style: GoogleFonts.specialElite(color: const Color(0xFF5A442E), fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B0000),
                foregroundColor: const Color(0xFFE8D3A5),
              ),
              onPressed: () async {
                if (nombreCtrl.text.isNotEmpty && recompensaCtrl.text.isNotEmpty) {
                  await FirebaseFirestore.instance.collection('Recompensas').add({
                    'Nombre': nombreCtrl.text,
                    'Recompensa': int.tryParse(recompensaCtrl.text) ?? 0,
                    'Ultimo Avistamiento': ubicacionCtrl.text.isEmpty ? 'Desconocida' : ubicacionCtrl.text,
                  });
                  // Cierra el panel de diálogo
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text('COLGAR CARTEL', style: GoogleFonts.specialElite(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0704), // Fondo oscuro base
      appBar: AppBar(
        title: Text('Recompensas', style: GoogleFonts.rye(fontSize: 24, letterSpacing: 2)),
        backgroundColor: const Color(0xFF1A1C1D), // Metal super oscuro
        foregroundColor: const Color(0xFFC59B27), // Latón brillante
        centerTitle: true,
        elevation: 8,
        shadowColor: const Color(0xFFC59B27),
      ),
      // Botón Flotante exclusivo para el Sheriff
      floatingActionButton: FirebaseAuth.instance.currentUser?.email == 'trmbolko@gmail.com'
          ? FloatingActionButton.extended(
              onPressed: () => _mostrarPanelAdmin(context),
              backgroundColor: const Color(0xFF8B0000), // Rojo sangre / sello de cera
              foregroundColor: const Color(0xFFE8D3A5),
              icon: const Icon(Icons.add),
              label: Text('NUEVO CARTEL', style: GoogleFonts.specialElite(fontWeight: FontWeight.bold)),
            )
          : null, // Usuarios comunes no ven nada
      body: Container(
        decoration: const BoxDecoration(
          // Eliminamos la imagen con problemas de CORS en Web y ponemos el mismo fondo radial de cámara de vapor del Login
          gradient: RadialGradient(
            colors: [Color(0xFF4A2F1D), Color(0xFF0C0704)],
            radius: 1.5,
            center: Alignment.center,
          ),
        ),
        // Leemos la colección Recompensas de la nube usando el SDK de Firestore que instalamos
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('Recompensas').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                  child: Text('Error al contactar al alguacil: ${snapshot.error}',
                      style: GoogleFonts.specialElite(color: Colors.white)));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFC59B27)));
            }

            final data = snapshot.requireData;

            if (data.docs.isEmpty) {
              return Center(
                child: Text('No hay forajidos por ahora.',
                    style: GoogleFonts.rye(color: Colors.white, fontSize: 24)),
              );
            }
            
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              itemCount: data.size,
              itemBuilder: (context, index) {
                final doc = data.docs[index];
                
                // Mapeamos los campos que vimos en la captura de Firebase Console
                return WantedPoster(
                  nombre: doc.data().toString().contains('Nombre') ? doc['Nombre'] : 'Desconocido',
                  recompensa: doc.data().toString().contains('Recompensa') ? doc['Recompensa']?.toString() ?? '0' : '0',
                  ubicacion: doc.data().toString().contains('Ultimo Avistamiento') ? doc['Ultimo Avistamiento'] : 'Desconocida',
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class WantedPoster extends StatelessWidget {
  final String nombre;
  final String recompensa;
  final String ubicacion;

  const WantedPoster({
    super.key,
    required this.nombre,
    required this.recompensa,
    required this.ubicacion,
  });

  @override
  Widget build(BuildContext context) {
    // Colores Tinta y Papel
    const Color inkColor = Color(0xFF2A2015); 
    const Color redInk = Color(0xFF8B0000); 

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: const Color(0xFFE8D3A5), // Papel añejado
        border: Border.all(color: const Color(0xFF5A442E), width: 3), // Borde exterior grueso
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 10,
            offset: Offset(5, 5),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Marco interno dibujado
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF8B6B4D), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 15),
                Text(
                  'SE BUSCA',
                  style: GoogleFonts.rye(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: inkColor,
                    letterSpacing: 4,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                ),
                Text(
                  '★ VIVO O MUERTO ★',
                  style: GoogleFonts.rye(
                    fontSize: 22,
                    color: redInk,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 25),
                
                // Contenedor de la foto del forajido usando imagen de silueta
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: inkColor, width: 4),
                    boxShadow: const [BoxShadow(color: Colors.black26, spreadRadius: 2, blurRadius: 4)],
                    image: const DecorationImage(
                      image: NetworkImage(
                          'https://upload.wikimedia.org/wikipedia/commons/e/ee/Unknown-person.gif'), // Silueta estándar
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(Color(0xFFE8D3A5), BlendMode.multiply)
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    nombre.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rye(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: inkColor,
                    ),
                  ),
                ),
                
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  height: 3,
                  color: inkColor,
                ),
                
                Text(
                  'RECOMPENSA EN EFECTIVO',
                  style: GoogleFonts.specialElite(
                    fontSize: 16,
                    color: redInk,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '\$$recompensa',
                    style: GoogleFonts.coda(
                      fontSize: 60,
                      fontWeight: FontWeight.w900,
                      color: inkColor,
                    ),
                  ),
                ),
                
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  height: 1.5,
                  color: inkColor,
                ),
                
                const SizedBox(height: 10),
                
                Text(
                  'ÚLTIMO AVISTAMIENTO:',
                  style: GoogleFonts.specialElite(
                    fontSize: 14,
                    color: inkColor,
                  ),
                ),
                Text(
                  ubicacion.toUpperCase(),
                  style: GoogleFonts.rye(
                    fontSize: 20,
                    color: inkColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          
          // Efectos de agujeros de bala para ambientación Steampunk/Western
          Positioned(
            top: 50,
            left: 10,
            child: Icon(Icons.emergency, color: inkColor.withOpacity(0.9), size: 28),
          ),
          Positioned(
            top: 25,
            right: 25,
            child: Icon(Icons.emergency, color: inkColor.withOpacity(0.7), size: 20),
          ),
          Positioned(
            bottom: 40,
            right: 15,
            child: Icon(Icons.emergency, color: inkColor.withOpacity(0.85), size: 32),
          ),
          Positioned(
            bottom: 90,
            left: 10,
            child: Icon(Icons.water_drop, color: redInk.withOpacity(0.4), size: 40),
          ),
        ],
      ),
    );
  }
}
