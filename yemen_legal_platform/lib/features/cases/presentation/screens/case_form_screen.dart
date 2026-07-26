import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../data/models/case_models.dart';
import '../providers/cases_provider.dart';

class CaseFormScreen extends StatefulWidget {
  final CaseModel? caseItem;

  const CaseFormScreen({super.key, this.caseItem});

  @override
  State<CaseFormScreen> createState() => _CaseFormScreenState();
}

class _CaseFormScreenState extends State<CaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _caseNumberCtrl;
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _courtCtrl;
  late final TextEditingController _feesPaidCtrl;
  late final TextEditingController _feesDueCtrl;
  String _status = 'open';
  String _stage = 'investigation';
  bool _isSubmitting = false;

  bool get _isEditing => widget.caseItem != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.caseItem?.titleAr ?? '');
    _caseNumberCtrl = TextEditingController(text: widget.caseItem?.caseNumber ?? '');
    _subjectCtrl = TextEditingController(text: widget.caseItem?.subjectAr ?? '');
    _courtCtrl = TextEditingController(text: widget.caseItem?.courtName ?? '');
    _feesPaidCtrl = TextEditingController(text: widget.caseItem?.feesPaid.toString() ?? '');
    _feesDueCtrl = TextEditingController(text: widget.caseItem?.feesDue.toString() ?? '');
    _status = widget.caseItem?.status ?? 'open';
    _stage = widget.caseItem?.stage ?? 'investigation';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _caseNumberCtrl.dispose();
    _subjectCtrl.dispose();
    _courtCtrl.dispose();
    _feesPaidCtrl.dispose();
    _feesDueCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final caseItem = CaseModel(
      id: widget.caseItem?.id ?? 0,
      caseNumber: _caseNumberCtrl.text.trim(),
      titleAr: _titleCtrl.text.trim(),
      subjectAr: _subjectCtrl.text.trim(),
      courtName: _courtCtrl.text.trim(),
      status: _status,
      stage: _stage,
      clientId: widget.caseItem?.clientId,
      feesPaid: double.tryParse(_feesPaidCtrl.text) ?? 0,
      feesDue: double.tryParse(_feesDueCtrl.text) ?? 0,
    );

    final provider = context.read<CasesProvider>();
    bool success;

    if (_isEditing) {
      success = await provider.updateCase(widget.caseItem!.id, caseItem);
    } else {
      success = await provider.createCase(caseItem);
    }

    setState(() => _isSubmitting = false);

    if (success && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: [const AppHomeButton()],
        title: Text(_isEditing ? context.l10n.casesEditTitle : context.l10n.casesAddTitle),
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryDarker],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : null,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: FadeIn(
              slideOffset: const Offset(0, 0.05),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- القسم الأول: تفاصيل القضية ---
                    Row(
                      children: [
                        const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'بيانات ومعلومات القضية الأساسية',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.goldColor : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _titleCtrl,
                      label: '${context.l10n.casesFormTitle} *',
                      icon: Icons.title_rounded,
                      validator: (v) => v == null || v.trim().isEmpty ? context.l10n.validationRequired : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _caseNumberCtrl,
                      label: context.l10n.casesNumber,
                      icon: Icons.tag_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _subjectCtrl,
                      label: context.l10n.casesSubject,
                      icon: Icons.description_rounded,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _courtCtrl,
                      label: context.l10n.casesCourt,
                      icon: Icons.account_balance_rounded,
                    ),
                    const SizedBox(height: 24),

                    // --- القسم الثاني: الحالة والمرحلة ---
                    Row(
                      children: [
                        const Icon(Icons.timeline_rounded, color: AppTheme.goldColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'حالة القضية والتقسيم القضائي',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.goldColor : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField<String>(
                      value: _status,
                      label: context.l10n.casesStatus,
                      icon: Icons.info_outline_rounded,
                      items: [
                        DropdownMenuItem(value: 'open', child: Text(context.l10n.casesStatusOpen)),
                        DropdownMenuItem(value: 'closed', child: Text(context.l10n.casesStatusClosed)),
                        DropdownMenuItem(value: 'archived', child: Text(context.l10n.casesStatusArchived)),
                      ],
                      onChanged: (v) => setState(() => _status = v ?? 'open'),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField<String>(
                      value: _stage,
                      label: context.l10n.casesStage,
                      icon: Icons.skip_next_rounded,
                      items: [
                        DropdownMenuItem(value: 'investigation', child: Text(context.l10n.casesStageInvestigation)),
                        DropdownMenuItem(value: 'trial', child: Text(context.l10n.casesStageTrial)),
                        DropdownMenuItem(value: 'appeal', child: Text(context.l10n.casesStageAppeal)),
                        DropdownMenuItem(value: 'execution', child: Text(context.l10n.casesStageExecution)),
                      ],
                      onChanged: (v) => setState(() => _stage = v ?? 'investigation'),
                    ),
                    const SizedBox(height: 24),

                    // --- القسم الثالث: التفاصيل المالية ---
                    Row(
                      children: [
                        const Icon(Icons.payments_rounded, color: AppTheme.goldColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'التفاصيل والرسوم المالية (ر.ي)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.goldColor : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _feesPaidCtrl,
                            label: context.l10n.casesFeesPaid,
                            icon: Icons.check_circle_rounded,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _feesDueCtrl,
                            label: context.l10n.casesFeesDue,
                            icon: Icons.error_rounded,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // --- أزرار التحكم وحفظ النموذج ---
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.goldColor.withAlpha(50),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.goldColor,
                            foregroundColor: AppTheme.primaryDarker,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryDarker),
                                )
                              : Text(
                                  _isEditing ? context.l10n.commonSave : context.l10n.casesAddTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                                ),
                        ),
                      ),
                    ),

                    if (context.watch<CasesProvider>().error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Center(
                          child: Text(
                            context.read<CasesProvider>().error!,
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      textDirection: TextDirection.rtl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: isDark ? AppTheme.goldColor : AppTheme.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(40) : Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(20) : Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.goldColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: isDark ? AppTheme.goldColor : AppTheme.primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(40) : Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(20) : Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.goldColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
