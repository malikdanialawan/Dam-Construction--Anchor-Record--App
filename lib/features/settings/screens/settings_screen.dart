import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _craftController = TextEditingController();

  String? _signaturePath;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('userName') ?? '';
      _craftController.text = prefs.getString('userCraft') ?? '';
      _signaturePath = prefs.getString('signaturePath');
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', _nameController.text.trim());
    await prefs.setString('userCraft', _craftController.text.trim());
    if (_signaturePath != null) {
      await prefs.setString('signaturePath', _signaturePath!);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Profile Settings Saved!'),
            backgroundColor: AppColors.successGreen),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _pickSignature() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _signaturePath = pickedFile.path;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _craftController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: TextFormField(
          controller: controller,
          style: AppTextStyles.body.copyWith(color: AppColors.textDark),
          decoration: InputDecoration(
            icon: Icon(icon, color: AppColors.primaryTeal),
            labelText: label,
            labelStyle: AppTextStyles.body,
            border: InputBorder.none,
          ),
        ),
      ),
    );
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
        title: Text('Profile & Settings', style: AppTextStyles.subheading),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryTeal))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personal Details',
                            style: AppTextStyles.heading.copyWith(fontSize: 20))
                        .animate()
                        .fade(delay: 200.ms),
                    const SizedBox(height: 16),
                    _buildTextField(
                            controller: _nameController,
                            label: 'Full Name (e.g., M. Sajid)',
                            icon: Icons.person_outline)
                        .animate()
                        .fade(delay: 300.ms)
                        .slideY(begin: 0.1),
                    _buildTextField(
                            controller: _craftController,
                            label: 'Craft (e.g., Trainee Supervisor)',
                            icon: Icons.work_outline)
                        .animate()
                        .fade(delay: 400.ms)
                        .slideY(begin: 0.1),
                    const SizedBox(height: 24),
                    Text('Digital Signature',
                            style: AppTextStyles.heading.copyWith(fontSize: 20))
                        .animate()
                        .fade(delay: 500.ms),
                    const SizedBox(height: 8),
                    Text('This signature will be appended to generated PDF reports if selected.',
                            style: AppTextStyles.body.copyWith(fontSize: 12))
                        .animate()
                        .fade(delay: 500.ms),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _pickSignature,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.primaryTeal.withOpacity(0.5),
                              style: BorderStyle.solid,
                              width: 2),
                        ),
                        child: _signaturePath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(File(_signaturePath!),
                                    fit: BoxFit.contain,
                                    width: double.infinity),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.draw,
                                      color: AppColors.textMuted, size: 40),
                                  const SizedBox(height: 8),
                                  Text('Tap to upload signature image',
                                      style: AppTextStyles.body),
                                ],
                              ),
                      )
                          .animate()
                          .scale(delay: 600.ms, curve: Curves.easeOutBack),
                    ),
                    const SizedBox(height: 40),
                    GestureDetector(
                      onTap: _saveSettings,
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primaryNavy.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6))
                          ],
                        ),
                        child: Center(
                          child: Text('Save Profile',
                              style: AppTextStyles.subheading
                                  .copyWith(color: Colors.white)),
                        ),
                      ),
                    ).animate().scale(delay: 700.ms, curve: Curves.easeOutBack),
                  ],
                ),
              ),
      ),
    );
  }
}
