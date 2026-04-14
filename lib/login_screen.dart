import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'home_screen.dart';

class SteamPunkLoginScreen extends StatefulWidget {
  const SteamPunkLoginScreen({super.key});

  @override
  State<SteamPunkLoginScreen> createState() => _SteamPunkLoginScreenState();
}

class _SteamPunkLoginScreenState extends State<SteamPunkLoginScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });
    try {
      // Ya que compilas en Chrome (Web), el paquete 'google_sign_in' choca al tratar de enlazar sus clases de Android/iOS.
      // Para solucionarlo de raíz, la forma universal y elegante es usar el GoogleAuthProvider integrado de Firebase Auth.
      final authProvider = GoogleAuthProvider();
      authProvider.addScope('email');
      
      UserCredential userCredential;

      // Usamos Popup directamente ya que en Chrome funciona maravillosamente sin dependencias de terceros.
      if (kIsWeb) {
        userCredential = await FirebaseAuth.instance.signInWithPopup(authProvider);
      } else {
        // En Móvil utiliza el nuevo método genérico sin depender de la librería externa rota.
        userCredential = await FirebaseAuth.instance.signInWithProvider(authProvider);
      }

      // 5. Verificamos que el widget siga montado para poder viajar a la siguiente pantalla
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fallo en el engranaje: $e', style: GoogleFonts.specialElite()),
            backgroundColor: Colors.red.shade900,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Paleta de colores del estilo Steampunk
    const Color brassColor = Color(0xFFC59B27); // Latón brillante
    const Color copperColor = Color(0xFFB87333); // Cobre cobrizo
    const Color darkMetal = Color(0xFF1A1C1D); // Metal asfalto muy oscuro

    return Scaffold(
      body: Container(
        // Fondo con un gradiente que simula una cámara esférica de vapor u horno
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF4A2F1D), Color(0xFF0C0704)],
            radius: 1.5,
            center: Alignment.center,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              decoration: BoxDecoration(
                color: darkMetal,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: brassColor, width: 4), // Marco grueso
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black87,
                    blurRadius: 20,
                    offset: Offset(0, 15),
                  ),
                  BoxShadow(
                    color: copperColor, // Brillantez rojiza
                    blurRadius: 10,
                    spreadRadius: -3,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.settings, // Engranaje superior central
                    size: 80,
                    color: brassColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'AETHER',
                    style: GoogleFonts.cinzel(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: brassColor,
                      letterSpacing: 6,
                    ),
                  ),
                  Text(
                    'CHRONICLES',
                    style: GoogleFonts.specialElite(
                      fontSize: 16,
                      color: copperColor,
                      letterSpacing: 10,
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  // Componente visual del Botón
                  _isLoading
                      ? const CircularProgressIndicator(color: brassColor)
                      : Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: copperColor.withOpacity(0.3),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A1608), // Color cuero viejo
                              foregroundColor: brassColor,
                              side: const BorderSide(color: brassColor, width: 2), // Borde metálico
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 5,
                            ),
                            icon: const Icon(Icons.g_mobiledata, size: 36, color: brassColor),
                            label: Text(
                              'Entrar con Google',
                              style: GoogleFonts.cinzel(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            onPressed: _signInWithGoogle,
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
