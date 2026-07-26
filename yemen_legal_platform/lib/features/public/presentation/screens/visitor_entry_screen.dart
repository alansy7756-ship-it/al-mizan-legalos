import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/common/glass_card.dart';

class VisitorEntryScreen extends StatefulWidget {
  const VisitorEntryScreen({super.key});
  @override
  State<VisitorEntryScreen> createState() => _VisitorEntryScreenState();
}

class _VisitorEntryScreenState extends State<VisitorEntryScreen> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _message;
  bool _registered = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; _message = null; });
    try {
      final http = HttpClient();
      await http.post('${ApiEndpoints.clients}register/', data: {
        'phone': _phoneController.text.trim(),
        'name': _nameController.text.trim(),
        'password': _passwordController.text,
      }, skipAuth: true);
      setState(() {
        _registered = true;
        _message = 'تم التسجيل بنجاح. سيتم تفعيل حسابك بعد مراجعة الإدارة.';
        _isLoading = false;
      });
    } on HttpException catch (e) {
      setState(() { _message = e.message; _isLoading = false; });
    } catch (e) {
      setState(() { _message = 'حدث خطأ في الاتصال'; _isLoading = false; });
    }
  }

  Future<void> _lookup() async {
    if (_phoneController.text.trim().isEmpty) return;
    setState(() { _isLoading = true; _message = null; });
    try {
      final http = HttpClient();
      final data = await http.post('${ApiEndpoints.clients}visitor/lookup/', data: {
        'phone': _phoneController.text.trim(),
      }, skipAuth: true);
      if (data['found'] == true) {
        setState(() {
          _message = 'مرحباً ${data['client_name']}، أنت مسجل في مكتب ${data['firm_name']}. يمكنك تسجيل الدخول من بوابة العميل.';
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _lookup());
  }

  @override
  void dispose() { _phoneController.dispose(); _nameController.dispose(); _passwordController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دخول كزائر')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: FadeIn(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.goldColor.withAlpha(15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.visibility_rounded, size: 48, color: AppTheme.goldColor),
                ),
                const SizedBox(height: 16),
                const Text('تصفح القوانين والخدمات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('سجل برقم جوالك للاطلاع على القوانين والبحث عن محامٍ', style: TextStyle(color: Colors.grey[600], fontSize: 13), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                GlassCard(
                  child: _registered
                      ? Column(children: [
                          const Icon(Icons.check_circle_rounded, color: Colors.green, size: 64),
                          const SizedBox(height: 16),
                          Text(_message!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: () => context.go('/visitor/browse'),
                            icon: const Icon(Icons.explore_rounded),
                            label: const Text('تصفح القوانين'),
                            style: FilledButton.styleFrom(backgroundColor: AppTheme.goldColor),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => context.go('/client-login'),
                            child: const Text('تسجيل دخول', style: TextStyle(color: AppTheme.goldColor)),
                          ),
                        ])
                      : Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              if (_message != null) Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(color: Colors.blue.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                                child: Text(_message!, style: const TextStyle(fontSize: 13)),
                              ),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                textDirection: TextDirection.ltr,
                                decoration: InputDecoration(
                                  labelText: 'رقم الجوال',
                                  prefixIcon: const Icon(Icons.phone_rounded),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'رقم الجوال مطلوب' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: 'الاسم',
                                  prefixIcon: const Icon(Icons.person_rounded),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: 'كلمة المرور',
                                  prefixIcon: const Icon(Icons.lock_rounded),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) => (v == null || v.length < 6) ? '6 أحرف على الأقل' : null,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: FilledButton.icon(
                                  onPressed: _isLoading ? null : _register,
                                  icon: _isLoading
                                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.person_add_rounded),
                                  label: Text(_isLoading ? 'جاري...' : 'تسجيل كزائر'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.goldColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextButton.icon(
                                onPressed: () => context.go('/visitor/browse'),
                                icon: const Icon(Icons.skip_next_rounded),
                                label: const Text('تخطي التسجيل'),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () => context.go('/login'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('العودة لتسجيل الدخول'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
