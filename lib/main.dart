import 'package:flutter/material.dart';
import 'core/utils/constants.dart';
import 'features/about/screens/splash_screen.dart';

void main() {
  runApp(const DamApp());
}

class DamApp extends StatelessWidget {
  const DamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayaz Descon Dam Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundLight,
        primaryColor: AppColors.primaryNavy,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surfaceWhite,
          iconTheme: IconThemeData(color: AppColors.primaryNavy),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
