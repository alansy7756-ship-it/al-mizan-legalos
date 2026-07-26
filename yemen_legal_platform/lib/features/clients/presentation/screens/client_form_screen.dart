import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../data/models/client_models.dart';
import '../providers/clients_provider.dart';

class ClientFormScreen extends StatefulWidget {
  final Client? client;

  const ClientFormScreen({super.key, this.client});

  @override
  State<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends State<ClientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _idNumberCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _notesCtrl;
  bool _isActive = true;
  bool _isSubmitting = false;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.client?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.client?.phone ?? '');
    _emailCtrl = TextEditingController(text: widget.client?.email ?? '');
    _idNumberCtrl = TextEditingController(text: widget.client?.idNumber ?? '');
    _addressCtrl = TextEditingController(text: widget.client?.address ?? '');
    _notesCtrl = TextEditingController(text: widget.client?.notes ?? '');
    _isActive = widget.client?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _idNumberCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final client = Client(
      id: widget.client?.id ?? 0,
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      idNumber: _idNumberCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      isActive: _isActive,
    );

    final provider = context.read<ClientsProvider>();
    bool success;

    if (_isEditing) {
      success = await provider.updateClient(widget.client!.id, client);
    } else {
      success = await provider.createClient(client);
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
        title: Text(_isEditing ? context.l10n.clientsEditTitle : context.l10n.clientsAddTitle),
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
            child: FadeIn(
              slideOffset: const Offset(0, 0.05),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- القسم الأول: بيانات العميل الشخصية ---
                    Row(
                      children: [
                        const Icon(Icons.person_outline_rounded, color: AppTheme.goldColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'معلومات العميل الشخصية',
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
                      controller: _nameCtrl,
                      label: '${context.l10n.clientsName} *',
                      icon: Icons.person_rounded,
                      validator: (v) => v == null || v.trim().isEmpty ? context.l10n.validationRequired : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _phoneCtrl,
                      label: context.l10n.commonPhone,
                      icon: Icons.phone_iphone_rounded,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emailCtrl,
                      label: context.l10n.commonEmail,
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v != null && v.isNotEmpty && !v.contains('@')) {
                          return context.l10n.validationEmail;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // --- القسم الثاني: الهوية الوطنية والموقع ---
                    Row(
                      children: [
                        const Icon(Icons.badge_outlined, color: AppTheme.goldColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'بطاقة الهوية والبيانات الإدارية',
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
                      controller: _idNumberCtrl,
                      label: context.l10n.clientsIdNumber,
                      icon: Icons.assignment_ind_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _addressCtrl,
                      label: context.l10n.commonAddress,
                      icon: Icons.location_on_rounded,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _notesCtrl,
                      label: context.l10n.commonNotes,
                      icon: Icons.note_add_rounded,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    // --- حالة تفعيل الحساب ---
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withAlpha(8), width: 0.8),
                      ),
                      child: SwitchListTile(
                        title: Text(
                          context.l10n.commonActive,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        activeColor: AppTheme.goldColor,
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- زر التثبيت والتسجيل ---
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
                                  _isEditing ? context.l10n.commonSave : context.l10n.clientsAddTitle,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                                ),
                        ),
                      ),
                    ),

                    if (context.watch<ClientsProvider>().error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Center(
                          child: Text(
                            context.read<ClientsProvider>().error!,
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
}
