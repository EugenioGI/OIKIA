import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:proyecto_materia/screens/welcome_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Intentamos inicializar. Si ya existe, el catch atrapará el error
    // pero la app seguirá funcionando porque ya está "viva".
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase inicializado con éxito");
  } catch (e) {
    // Si entra aquí por "duplicate-app", simplemente ignoramos el error
    // porque significa que Firebase ya está listo para usarse.
    if (e.toString().contains('duplicate-app')) {
      print("Firebase ya estaba activo (Instancia duplicada ignorada)");
    } else {
      print("Error real al iniciar Firebase: $e");
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oikia App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}
