import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  final VoidCallback onGoogleSignIn;
  const LoginScreen({super.key, required this.onGoogleSignIn});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo con imagen
          Image.asset(
            'assets/fondo_inicio.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            
            color: const Color.fromRGBO(0, 0, 0, 0.4),
          ),
          Column(
           
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Logo y texto
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50.0),
                child: Image.asset(
                  'assets/loglogin.png',
                  height: 280,
                ),
              ),
              const Spacer(flex: 3),
              
              // Botón Google
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Image.asset(
                    'assets/google_icon.png',
                    height: 20,
                  ),
                  label: const Text(
                    'Acceder con google',
                    style: TextStyle(fontSize: 15),
                  ),
                  onPressed: onGoogleSignIn,
                ),
              ),
              const SizedBox(height: 60),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: const Text(
                  '¿Problemas para acceder?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ],
      ),
    );
  }
}
