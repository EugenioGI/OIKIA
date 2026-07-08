import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Instancia básica
  final LocalAuthentication auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    // Ejecutar después de cargar la interfaz
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revisarHuella();
    });
  }

  Future<void> _revisarHuella() async {
    try {
      // La forma más simple posible que acepta CUALQUIER versión de local_auth
      bool exito = await auth.authenticate(
        localizedReason: 'Escanea tu huella para entrar a Oikia',
      );

      if (exito && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      // Si hay error, lo vemos en consola pero la app no truena
      debugPrint("Error biometría: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fingerprint, size: 100, color: Color(0xFF1F41BB)),
            const SizedBox(height: 20),
            const Text(
              "Acceso Protegido",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F41BB),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Usa tu sensor para continuar"),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _revisarHuella,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F41BB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
              ),
              child: const Text("INTENTAR DE NUEVO"),
            ),
          ],
        ),
      ),
    );
  }
}
