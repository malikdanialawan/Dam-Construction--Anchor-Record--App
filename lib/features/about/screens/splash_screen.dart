import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/constants.dart';
// FIX IS HERE: Changed from ../../../ to ../../
import '../../company/screens/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight, // Bright background
      body: Stack(
        children: [
          // 1. Background Grid (The Blueprint feel - Light mode)
          Positioned.fill(
            child: Opacity(
              opacity: 0.05, // Subtle grid
              child: CustomPaint(painter: BlueprintGridPainter()),
            ),
          ),

          // 2. Main Branding Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Dam Icon
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    const Icon(Icons.foundation_rounded,
                        size: 100, color: AppColors.borderLight),
                    const Icon(Icons.waves_rounded,
                            size: 80, color: AppColors.primaryTeal)
                        .animate(onPlay: (c) => c.repeat())
                        .moveY(
                            begin: 10,
                            end: -5,
                            duration: 2.seconds,
                            curve: Curves.easeInOut)
                        .tint(color: AppColors.primaryTeal.withOpacity(0.8)),
                  ],
                ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),

                const SizedBox(height: 30),

                Text(
                  'AYAZ DESCON',
                  style: AppTextStyles.heading.copyWith(
                    letterSpacing: 8,
                    fontSize: 28,
                    color: AppColors.primaryNavy,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.2),

                const SizedBox(height: 10),

                Text(
                  'DAM CONSTRUCTION MANAGEMENT',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primaryTeal,
                    letterSpacing: 2,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),

          // 3. The Credits
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Client Credit
                Text(
                  'EXCLUSIVELY CRAFTED FOR',
                  style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      letterSpacing: 2),
                ).animate().fadeIn(delay: 1200.ms),
                const SizedBox(height: 4),
                Text(
                  'AIJAZ AHMAD',
                  style: TextStyle(
                      color: AppColors.primaryNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1),
                )
                    .animate()
                    .fadeIn(delay: 1400.ms)
                    .shimmer(delay: 2.seconds, color: AppColors.primaryTeal),

                const SizedBox(height: 30),

                // Developer Signature
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        width: 40, height: 1, color: AppColors.borderLight),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'ENGINEERED BY DANIAL MALIK',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    Container(
                        width: 40, height: 1, color: AppColors.borderLight),
                  ],
                ).animate().fadeIn(delay: 1800.ms).slideY(begin: 0.5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Light mode Painter for the Blueprint background effect
class BlueprintGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryNavy
      ..strokeWidth = 0.5;
    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
