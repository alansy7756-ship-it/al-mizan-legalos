import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/network/http_client.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _error = null; _successMessage = null; });

    try {
      final http = HttpClient();
      final data = await http.post('/firms/activate/', data: {
        'code': _codeController.text.trim(),
      });

      setState(() {
        _successMessage = data['message'] as String? ?? 'تم تفعيل حسابك بنجاح!';
        _isLoading = false;
      });

      if (data['firm'] != null) {
        if (mounted) {
          context.read<AuthProvider>().activateCurrentFirm(data['firm'] as Map<String, dynamic>);
        }
      }

      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.go('/'); // Redirect to correct dashboard
      }
    } on HttpException catch (e) {
      setState(() { _error = e.message; _isLoading = false; });
    } catch (e) {
      setState(() { _error = 'حدث خطأ في الاتصال بالسيرفر. يرجى المحاولة لاحقاً.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeIn(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1A2A4A), Color(0xFF0D1B3E)]),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppTheme.goldColor.withAlpha(40), blurRadius: 24, offset: const Offset(0, 8))],
                    ),
                    child: const Icon(Icons.lock_person_rounded, size: 56, color: AppTheme.goldColor),
                  ),
                  const SizedBox(height: 24),
                  const Text('ميزان القانوني', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('تفعيل وتنشيط اشتراك المكتب', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                  const SizedBox(height: 32),
                  GlassCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'تنبيه: حسابك غير نشط',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.goldColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'يرجى إدخال كود التفعيل الممنوح لك من قبل الإدارة لتنشيط مكتبك واستخدام كافة خدمات التطبيق.',
                            style: TextStyle(fontSize: 12, color: Colors.grey[400], height: 1.6),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          if (_error != null) Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(color: Colors.red.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              const Icon(Icons.error_rounded, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13))),
                            ]),
                          ),
                          if (_successMessage != null) Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(color: Colors.green.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_successMessage!, style: const TextStyle(color: Colors.green, fontSize: 13))),
                            ]),
                          ),
                          TextFormField(
                            controller: _codeController,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2, color: AppTheme.goldColor),
                            decoration: InputDecoration(
                              labelText: 'كود التفعيل (License Key)',
                              prefixIcon: const Icon(Icons.key_rounded),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              hintText: 'XXXX-XXXX-XXXX',
                              hintStyle: TextStyle(color: Colors.grey[600], letterSpacing: 0, fontSize: 12),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'كود التفعيل مطلوب' : null,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: _isLoading ? null : _activate,
                              icon: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.bolt_rounded),
                              label: Text(_isLoading ? 'جاري التحقق والتفعيل...' : 'تنشيط الحساب الآن'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.goldColor,
                                foregroundColor: AppTheme.primaryDarker,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('لا تمتلك كود تفعيل؟', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  WhatsAppUtils.whatsAppButton(
                    phone: '967771027922',
                    message: 'السلام عليكم، أود شراء كود تفعيل لتطبيق ميزان القانوني لمكتبي: ${auth.currentFirm?['name'] ?? ''}',
                    label: 'تواصل مع الدعم الفني لشراء كود تفعيل',
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: () => auth.logout(),
                    icon: const Icon(Icons.logout_rounded, size: 18, color: Colors.red),
                    label: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
