import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/constants.dart';
import '../../../core/database/local_db.dart';
import '../models/company.dart';

class CompanyFormScreen extends StatefulWidget {
  const CompanyFormScreen({super.key});

  @override
  State<CompanyFormScreen> createState() => _CompanyFormScreenState();
}

class _CompanyFormScreenState extends State<CompanyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveCompany() async {
    if (_formKey.currentState!.validate()) {
      final String uniqueId = DateTime.now().millisecondsSinceEpoch.toString();
      final newCompany =
          Company(id: uniqueId, name: _nameController.text.trim());

      await LocalDatabase.instance.insertCompany(newCompany);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${newCompany.name} Added!'),
            backgroundColor: AppColors.successGreen,
          ),
        );
        Navigator.pop(context, true);
      }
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
        title: Text('Add New Company', style: AppTextStyles.subheading),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Company Details', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                Text('Enter the name of the drilling contractor.',
                    style: AppTextStyles.body),
                const SizedBox(height: 32),

                // Bright Input Field
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: _nameController,
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.textDark, fontSize: 16),
                    decoration: InputDecoration(
                      icon: const Icon(Icons.business_rounded,
                          color: AppColors.primaryTeal),
                      labelText: 'Company Name (e.g., Ray Engineering)',
                      labelStyle: AppTextStyles.body,
                      border: InputBorder.none,
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'Please enter a name' : null,
                  ),
                ).animate().fade(delay: 200.ms).slideY(begin: 0.1),

                const SizedBox(height: 32),

                // Save Button
                GestureDetector(
                  onTap: _saveCompany,
                  child: Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryTeal.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'Save Company',
                        style: AppTextStyles.subheading
                            .copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ).animate().scale(delay: 300.ms, curve: Curves.easeOutBack),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
