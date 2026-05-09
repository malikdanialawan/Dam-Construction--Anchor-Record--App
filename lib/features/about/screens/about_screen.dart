import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _contactOnWhatsApp() async {
    final Uri whatsappUri = Uri.parse(
        "https://wa.me/923156768812?text=Hi%20Danial,%20I%20saw%20your%20Dam%20Tracker%20app%20and%20would%20like%20to%20discuss%20a%20project!");

    try {
      if (!await launchUrl(whatsappUri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch WhatsApp');
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryNavy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Developer Profile', style: AppTextStyles.subheading),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryTeal.withOpacity(0.1),
                      border:
                          Border.all(color: AppColors.primaryTeal, width: 2),
                    ),
                    child: const Icon(Icons.bolt_rounded,
                        size: 45, color: AppColors.primaryTeal),
                  ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 24),
                  Text('Danial Malik', style: AppTextStyles.heading),
                  Text('Software Engineer & Flutter Expert',
                      style: AppTextStyles.body.copyWith(
                          color: AppColors.primaryTeal,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Divider(color: AppColors.borderLight),
                  const SizedBox(height: 24),
                  Text(
                    'Transforming Ideas into Digital Reality',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subheading,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'I specialize in building high-performance mobile applications and modern web solutions tailored to business needs. Whether you need a construction management tool or a creative digital platform, I am ready to deliver.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 32),
                  GestureDetector(
                    onTap: _contactOnWhatsApp,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFF25D366).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 6))
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.chat_bubble_outline_rounded,
                              color: Colors.white, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            'Discuss Your Project',
                            style: AppTextStyles.body.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .shimmer(delay: 2.seconds, duration: 1500.ms)
                      .scale(
                          duration: 2.seconds,
                          begin: const Offset(1, 1),
                          end: const Offset(1.02, 1.02)),
                  const SizedBox(height: 32),
                  Text('© 2026 | Engineered with Precision',
                      style: AppTextStyles.body.copyWith(fontSize: 10)),
                ],
              ),
            ),
          ).animate().fade(delay: 300.ms).slideY(begin: 0.1),
        ),
      ),
    );
  }
}
