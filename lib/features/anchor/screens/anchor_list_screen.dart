import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart'; // Needed for sharing the PDF
import '../../../core/utils/constants.dart';
import '../../../core/database/local_db.dart';
import '../../company/models/company.dart';
import '../models/anchor.dart';
import 'anchor_form_screen.dart';
import '../../report/services/pdf_service.dart'; // Needed for generating the PDF

class AnchorListScreen extends StatefulWidget {
  final Company company;

  const AnchorListScreen({super.key, required this.company});

  @override
  State<AnchorListScreen> createState() => _AnchorListScreenState();
}

class _AnchorListScreenState extends State<AnchorListScreen> {
  List<Anchor> _anchors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshAnchors();
  }

  Future<void> _refreshAnchors() async {
    setState(() => _isLoading = true);
    final data =
        await LocalDatabase.instance.getAnchorsForCompany(widget.company.id);
    setState(() {
      _anchors = data;
      _isLoading = false;
    });
  }

  // --- Delete an Anchor ---
  Future<void> _deleteAnchor(Anchor anchor) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        title: Text('Delete Record?', style: AppTextStyles.subheading),
        content: Text(
            'Are you sure you want to delete Hole No: ${anchor.holeNo}?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(
                context, false), // FIXED: onPressed instead of onTap
            child: Text('Cancel', style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
                context, true), // FIXED: onPressed instead of onTap
            child: Text('Delete',
                style: AppTextStyles.body.copyWith(
                    color: AppColors.errorRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalDatabase.instance.deleteAnchor(anchor.id);
      _refreshAnchors();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Record deleted'),
              backgroundColor: AppColors.errorRed),
        );
      }
    }
  }

  // --- PDF GENERATOR POPUP DIALOG ---
  Future<void> _triggerPdfGeneration() async {
    if (_anchors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No anchors to export!'),
            backgroundColor: AppColors.errorRed),
      );
      return;
    }

    // Temporary controllers for the popup form (pre-filled with standard Descon values)
    final locCtrl = TextEditingController(text: 'Lower Stilling Basin LSB-TGA');
    final bitCtrl = TextEditingController(text: '160');
    final elevCtrl = TextEditingController(text: '381-382');
    final remarkCtrl = TextEditingController(
        text:
            '${_anchors.length} No\'s holes Re-drilled and also anchor installed in these drilling');

    bool incSubCon = true;
    bool incVerifier = false;
    bool incApprover = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Report Details',
                      style: AppTextStyles.heading.copyWith(fontSize: 22)),
                  const SizedBox(height: 16),

                  // Input Fields for the Header & Footer
                  TextField(
                      controller: locCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Location', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: TextField(
                              controller: bitCtrl,
                              decoration: const InputDecoration(
                                  labelText: 'Bit Dia (mm)',
                                  border: OutlineInputBorder()))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: TextField(
                              controller: elevCtrl,
                              decoration: const InputDecoration(
                                  labelText: 'Elevation (m)',
                                  border: OutlineInputBorder()))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                      controller: remarkCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'Remarks', border: OutlineInputBorder())),
                  const SizedBox(height: 16),

                  // Signature Toggles
                  Text('Imprint Signatures', style: AppTextStyles.subheading),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title:
                        Text('Sub-Contractor (You)', style: AppTextStyles.body),
                    activeColor: AppColors.primaryTeal,
                    value: incSubCon,
                    onChanged: (val) => setModalState(() => incSubCon = val),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Verifier (Aijaz Ahmad)',
                        style: AppTextStyles.body),
                    activeColor: AppColors.primaryTeal,
                    value: incVerifier,
                    onChanged: (val) => setModalState(() => incVerifier = val),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Approver (Descon)', style: AppTextStyles.body),
                    activeColor: AppColors.primaryTeal,
                    value: incApprover,
                    onChanged: (val) => setModalState(() => incApprover = val),
                  ),

                  const SizedBox(height: 24),

                  // Generate Button
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(context); // Close dialog

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Generating PDF...'),
                            backgroundColor: AppColors.primaryNavy),
                      );

                      try {
                        final String filePath =
                            await PdfService.generateAndSaveReport(
                          company: widget.company,
                          anchors: _anchors,
                          location: locCtrl.text,
                          bitDia: bitCtrl.text,
                          elevation: elevCtrl.text,
                          remarks: remarkCtrl.text,
                          imprintSubContractor: incSubCon,
                          imprintVerifier: incVerifier,
                          imprintApprover: incApprover,
                        );

                        await Share.shareXFiles([XFile(filePath)],
                            text: 'Drilling Record for ${widget.company.name}');
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: AppColors.errorRed));
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                          color: AppColors.primaryTeal,
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                          child: Text('Generate & Share PDF',
                              style: AppTextStyles.subheading
                                  .copyWith(color: Colors.white))),
                    ),
                  )
                      .animate()
                      .scale(curve: Curves.easeOutBack, duration: 400.ms),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        });
      },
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.company.name,
                style: AppTextStyles.heading.copyWith(fontSize: 20)),
            Text('Drilling Records',
                style: AppTextStyles.body.copyWith(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded,
                color: AppColors.primaryTeal),
            onPressed: _triggerPdfGeneration,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryTeal))
            : _anchors.isEmpty
                ? Center(
                    child: Text(
                      'No drilling records yet.\nTap the + button to add one!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(fontSize: 16),
                    ).animate().fade(delay: 300.ms),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 16.0),
                    itemCount: _anchors.length,
                    itemBuilder: (context, index) {
                      final anchor = _anchors[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderLight),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.pin_drop_rounded,
                                            color: AppColors.primaryTeal,
                                            size: 18),
                                        const SizedBox(width: 8),
                                        Text('Hole: ${anchor.holeNo}',
                                            style: AppTextStyles.subheading),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                        'RD: ${anchor.rd} | Depth: ${anchor.depth}',
                                        style: AppTextStyles.body.copyWith(
                                            color: AppColors.textDark)),
                                    Text(anchor.description,
                                        style: AppTextStyles.body
                                            .copyWith(fontSize: 11),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.errorRed),
                                onPressed: () => _deleteAnchor(anchor),
                              ),
                            ],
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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    AnchorFormScreen(company: widget.company)),
          );
          if (result == true) {
            _refreshAnchors();
          }
        },
        backgroundColor: AppColors.primaryNavy,
        child: const Icon(Icons.add, color: Colors.white),
      ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
    );
  }
}
