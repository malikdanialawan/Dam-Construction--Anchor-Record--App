import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/constants.dart';
import '../../../core/database/local_db.dart';
import '../models/company.dart';
import 'company_form_screen.dart';
import '../../anchor/screens/anchor_list_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../about/screens/about_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Company> _companies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshCompanies();
  }

  Future<void> _refreshCompanies() async {
    setState(() => _isLoading = true);
    final data = await LocalDatabase.instance.getAllCompanies();
    setState(() {
      _companies = data;
      _isLoading = false;
    });
  }

  // --- Delete Functionality ---
  Future<void> _deleteCompany(Company company) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        title: Text('Delete Company?', style: AppTextStyles.subheading),
        content: Text(
          'This will delete ${company.name} and ALL of its drilling records. This cannot be undone.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // FIXED: onPressed
            child: Text('Cancel', style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), // FIXED: onPressed
            child: Text(
              'Delete',
              style: AppTextStyles.body.copyWith(
                color: AppColors.errorRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalDatabase.instance.deleteCompany(company.id);
      _refreshCompanies();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Company deleted'),
            backgroundColor: AppColors.errorRed,
          ),
        );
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
        title: Text('Dashboard',
            style: AppTextStyles.heading.copyWith(fontSize: 24)),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.primaryNavy),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: AppColors.primaryNavy),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Text(
                'Select a contractor to manage drilling records.',
                style: AppTextStyles.body,
              ).animate().fade(duration: 600.ms),
            ),

            // Company List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryTeal),
                    )
                  : _companies.isEmpty
                      ? Center(
                          child: Text(
                            'No companies added yet.\nTap the + button below.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(fontSize: 16),
                          ).animate().fade(),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          itemCount: _companies.length,
                          itemBuilder: (context, index) {
                            final company = _companies[index];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AnchorListScreen(company: company),
                                    ),
                                  ).then((_) => _refreshCompanies());
                                },
                                child: Container(
                                  height: 90,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceWhite,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                        color: AppColors.borderLight),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryTeal
                                              .withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                            Icons.engineering_rounded,
                                            color: AppColors.primaryTeal),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              company.name,
                                              style: AppTextStyles.subheading,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Manage Records',
                                              style:
                                                  AppTextStyles.body.copyWith(
                                                fontSize: 12,
                                                color: AppColors.primaryTeal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Delete Button
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            color: AppColors.errorRed),
                                        onPressed: () =>
                                            _deleteCompany(company),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                                .animate()
                                .scale(
                                    delay: (100 * index).ms,
                                    curve: Curves.easeOutBack)
                                .fadeIn();
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CompanyFormScreen()),
          );
          if (result == true) {
            _refreshCompanies();
          }
        },
        backgroundColor: AppColors.primaryNavy,
        child: const Icon(Icons.add, color: Colors.white),
      ).animate().scale(delay: 500.ms, curve: Curves.easeOutBack),
    );
  }
}
