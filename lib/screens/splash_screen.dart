import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Espera 2 segundos y navega a la pantalla de bienvenida
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 7), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Esquinas verdes
          Positioned(
            top: -40,
            left: -40,
            child: _buildCorner(),
          ),
          Positioned(
            top: -40,
            right: -40,
            child: Transform.rotate(
              angle: 1.57,
              child: _buildCorner(),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Transform.rotate(
              angle: -1.57,
              child: _buildCorner(),
            ),
          ),
          Positioned(
            bottom: -40,
            right: -40,
            child: Transform.rotate(
              angle: 3.14,
              child: _buildCorner(),
            ),
          ),

          // Imagen principal
          Center(
            child: Image.asset(
              "assets/images/welcome_plant.png", // asegúrate de la ruta
              width: 280,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner() {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.green.shade300,
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}
