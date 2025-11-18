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
              // Logo y texto
             const SizedBox(height: 25),
              Image.asset(
                'assets/logo.png',
                height: 350,
              ),
              const SizedBox(height:0 ),
             
              
             
              // Botón Google
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Image.asset(
                    'assets/google_icon.png',
                    height: 24,
                  ),
                  label: const Text('Acceder con google'),
                  onPressed: onGoogleSignIn,
                ),
              ),
              const SizedBox(height: 100),
              const Text(
                '¿Problemas para acceder? Contacta a tu supervisor.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ],
      ),
    );
  }
}
