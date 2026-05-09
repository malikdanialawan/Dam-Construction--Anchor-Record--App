import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/constants.dart';
import '../../../core/database/local_db.dart';
import '../../company/models/company.dart';
import '../models/anchor.dart';

class AnchorFormScreen extends StatefulWidget {
  final Company company;

  const AnchorFormScreen({super.key, required this.company});

  @override
  State<AnchorFormScreen> createState() => _AnchorFormScreenState();
}

class _AnchorFormScreenState extends State<AnchorFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _holeNoController = TextEditingController();
  final TextEditingController _rdController = TextEditingController();
  final TextEditingController _depthController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController(
      text: 'Re-drilled and anchor installed,'); // Default text from your paper

  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _holeNoController.dispose();
    _rdController.dispose();
    _depthController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryNavy,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveAnchor() async {
    if (_formKey.currentState!.validate()) {
      final String uniqueId = DateTime.now().millisecondsSinceEpoch.toString();

      final newAnchor = Anchor(
        id: uniqueId,
        companyId: widget.company.id,
        holeNo: _holeNoController.text.trim(),
        rd: _rdController.text.trim(),
        depth: _depthController.text.trim() + 'm', // Automatically append 'm'
        date: _selectedDate,
        description: _descriptionController.text.trim(),
      );

      await LocalDatabase.instance.insertAnchor(newAnchor);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Record Saved!'),
              backgroundColor: AppColors.successGreen),
        );
        Navigator.pop(context, true);
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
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
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppTextStyles.body.copyWith(color: AppColors.textDark),
          decoration: InputDecoration(
            icon: Icon(icon, color: AppColors.primaryTeal),
            labelText: label,
            labelStyle: AppTextStyles.body,
            border: InputBorder.none,
          ),
          validator: (value) => value!.isEmpty ? 'Required' : null,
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
        title: Text('New Drilling Record', style: AppTextStyles.subheading),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                    controller: _holeNoController,
                    label: 'Hole No (e.g., 00727)',
                    icon: Icons.tag),
                _buildTextField(
                    controller: _rdController,
                    label: 'RD (e.g., 0+768)',
                    icon: Icons.map_outlined),
                _buildTextField(
                    controller: _depthController,
                    label: 'Hole Depth (m)',
                    icon: Icons.straighten,
                    keyboardType: TextInputType.number),
                _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    icon: Icons.notes),

                // Date Picker
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month,
                            color: AppColors.primaryTeal),
                        const SizedBox(width: 16),
                        Text(
                          "Drilling Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.textDark),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Save Button
                GestureDetector(
                  onTap: _saveAnchor,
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
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'Save Record',
                        style: AppTextStyles.subheading
                            .copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ).animate().scale(delay: 300.ms, curve: Curves.easeOutBack),
              ],
            ).animate().fade(delay: 200.ms).slideY(begin: 0.1),
          ),
        ),
      ),
    );
  }
}
