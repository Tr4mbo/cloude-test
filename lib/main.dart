import 'package:flutter/material.dart';
// Importación requerida para el núcleo de Firebase en Flutter. 
// Es la que provee los métodos inicializadores generales de la plataforma.
import 'package:firebase_core/firebase_core.dart';
// Este archivo es el que se te generó automáticamente hace un momento al ejecutar 'flutterfire configure'.
// Contiene tus credenciales privadas dependientes de plataforma (Android, iOS o Web).
import 'firebase_options.dart';
import 'login_screen.dart';

void main() {
  // 1. Inicializa los "Bindings" (Puentes) de la estructura o framework de Flutter.
  // ¿Por qué es estrictamente necesario?: Firebase depende en gran medida de los "MethodChannels", 
  // los cuales son canales de comunicación entre Flutter (Dart) y el código nativo de Java/Swift
  // directamente en la tarjeta lógica de tu equipo. Si no incluimos esta línea, el puente de 
  // interconexión no existirá a tiempo para configurar Firebase y la aplicación crasheará de golpe.
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Ejecutar la función de inicialización directa de tu proyecto en la nube.
  // ¿Por qué es estrictamente necesario?: La aplicación no sabe a dónde enviar sus futuros 
  // datos de base de datos o cuentas de usuario. Al llamar '.initializeApp', le indicamos a 
  // qué servidor apuntar exactamente basados en las 'DefaultFirebaseOptions.currentPlatform'.
  // Almacenamos el resultado en una de promesa ('Future') en vez de poner la palabra clave 'await',
  // porque si usáramos 'await', la app entera se quedaría conjelada en negro hasta que Firebase 
  // contestara (esto arruina la experiencia de esperar el FutureBuilder).
  final Future<FirebaseApp> inicializacionFirebase = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Montar y pintar en lienzo la aplicación pasándole la promesa que hicimos a Firebase arriba.
  runApp(MyApp(firebaseFuture: inicializacionFirebase));
}

class MyApp extends StatelessWidget {
  // Recibimos nuestro Future asíncrono pasándolo por medio del constructor.
  final Future<FirebaseApp> firebaseFuture;

  const MyApp({super.key, required this.firebaseFuture});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Demo Conexion Firebase',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Test de Firebase Cloud'),
          centerTitle: true,
        ),
        // FutureBuilder nos ayuda a reaccionar automáticamente dibujando 3 distintos 
        // componentes basándose en el estado de vida interno del 'firebaseFuture'.
        body: FutureBuilder<FirebaseApp>(
          future: firebaseFuture,
          builder: (context, snapshot) {
            
            // Estado 1: ERRORES
            // En caso de que no haya conexión a internet, o las credenciales generadas fueron inválidas.
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error de conexión:\n${snapshot.error}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            // Estado 2: ÉXITO TOTAL
            // La promesa se ha resuelto. ConnectionState finalizó ('done'). 
            // Procedemos a cargar nuestra elegante ventana de Login Steampunk.
            if (snapshot.connectionState == ConnectionState.done) {
              return const SteamPunkLoginScreen();
            }

            // Estado 3: DE ESPERA
            // La conexión está en progreso y no cayó en error. 
            // Mostramos el spinner cargando.
            return const Center(
              child: CircularProgressIndicator(),
            );
            
          },
        ),
      ),
    );
  }
}
