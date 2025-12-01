import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math' as math;

// Controllers
import '../controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    // Tunggu 3 detik sebelum navigasi
    await Future.delayed(const Duration(seconds: 3));

    // Cek status login dan navigasi ke halaman yang sesuai
    final isLoggedIn = Get.find<AuthController>().isLoggedIn.value;

    if (isLoggedIn) {
      Get.offAllNamed('/home');
    } else {
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo dengan animasi loading profesional
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer circular loading animation
                SizedBox(
                  width: 160,
                  height: 160,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                  ),
                ),

                // Inner circular loading animation dengan putaran berlawanan
                SizedBox(
                  width: 180,
                  height: 180,
                  child: Transform.rotate(
                    angle: -math.pi / 4,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: 0.7,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(
                          context,
                        ).colorScheme.secondary.withOpacity(0.8),
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),

                // Pulse animation untuk efek visual
                TweenAnimationBuilder<double>(
                  duration: const Duration(seconds: 2),
                  tween: Tween<double>(begin: 0.8, end: 1.2),
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Icon dari assets di tengah dengan background
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Nama aplikasi dengan animasi fade
            AnimatedOpacity(
              opacity: 1.0,
              duration: const Duration(seconds: 2),
              child: const Text(
                'Corner Garage',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
