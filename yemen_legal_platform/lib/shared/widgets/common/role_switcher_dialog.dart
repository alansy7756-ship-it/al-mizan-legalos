import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class RoleSwitcherDialog extends StatefulWidget {
  const RoleSwitcherDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const RoleSwitcherDialog(),
    );
  }

  @override
  State<RoleSwitcherDialog> createState() => _RoleSwitcherDialogState();
}

class _RoleSwitcherDialogState extends State<RoleSwitcherDialog> {
  bool _isLoading = false;
  int _selectedTrainee = 1;
  int _selectedClient = 1;

  Future<void> _switchUser({
    required String type, // 'lawyer', 'trainee', 'client', 'engineer'
    required String identity, // email or phone
    required String password,
    required String roleTitle,
  }) async {
    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();

    // 1. تسجيل خروج سريع
    await auth.logout();

    // 2. تسجيل دخول بالهوية الجديدة
    bool success = false;
    if (type == 'client') {
      success = await auth.clientLogin(identity, password);
    } else {
      success = await auth.login(identity, password);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context); // إغلاق الدايلوج
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تم التحول بنجاح إلى دور: $roleTitle',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.emerald,
          duration: const Duration(seconds: 3),
        ),
      );

      // التوجيه إلى الشاشة المناسبة
      final role = auth.user?['role'] as String?;
      switch (role) {
        case 'engineer':
          context.go('/engineer');
        case 'lead_lawyer':
          context.go('/lead-lawyer');
        case 'trainee':
          context.go('/trainee');
        case 'client':
          context.go('/client');
        default:
          context.go('/');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل التحول: ${auth.error ?? "خطأ غير معروف"}'),
          backgroundColor: AppTheme.rose,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0F1A30),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.goldColor, width: 1.5),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.goldColor.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.swap_horizontal_circle_rounded, color: AppTheme.goldColor, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'محاكاة الأدوار والتنقل الفوري',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        Text(
                          'المكتب التجريبي للمحاماة',
                          style: TextStyle(fontSize: 12, color: AppTheme.goldColor, fontFamily: 'Cairo'),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 24),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: AppTheme.goldColor),
                        SizedBox(height: 16),
                        Text(
                          'جاري جلب البيانات والتحول للدور المحدد...',
                          style: TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // 1. المحامي الأصيل
                _buildRoleCard(
                  title: 'المحامي الأصيل (مدير المكتب)',
                  subtitle: 'lawyer@demo.com',
                  badge: 'صلاحيات كاملة',
                  badgeColor: AppTheme.goldColor,
                  icon: Icons.gavel_rounded,
                  onTap: () => _switchUser(
                    type: 'lawyer',
                    identity: 'lawyer@demo.com',
                    password: 'demo2026',
                    roleTitle: 'المحامي الأصيل',
                  ),
                ),
                const SizedBox(height: 12),

                // 2. المتدربون (10 متدربين)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withAlpha(20)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.school_rounded, color: Colors.cyanAccent, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'اختبار أداء المتدربين (10 متدربين):',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Cairo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _selectedTrainee,
                              dropdownColor: const Color(0xFF1E293B),
                              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 13),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: List.generate(
                                10,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text('متدرب ${i + 1} تجريبي (trainee${i + 1}@demo.com)'),
                                ),
                              ),
                              onChanged: (v) => setState(() => _selectedTrainee = v ?? 1),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyanAccent.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            onPressed: () => _switchUser(
                              type: 'trainee',
                              identity: 'trainee$_selectedTrainee@demo.com',
                              password: 'demo2026',
                              roleTitle: 'متدرب $_selectedTrainee تجريبي',
                            ),
                            child: const Text('دخول', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 3. العملاء (50 عميل نشط)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withAlpha(20)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.person_rounded, color: AppTheme.emerald, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'اختبار تجربة العميل (بوابة العميل):',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Cairo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _selectedClient,
                              dropdownColor: const Color(0xFF1E293B),
                              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 13),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              items: List.generate(
                                50,
                                (i) => DropdownMenuItem(
                                  value: i + 1,
                                  child: Text('عميل ${i + 1} (هاتف: 770000${(i + 1).toString().padLeft(3, '0')})'),
                                ),
                              ),
                              onChanged: (v) => setState(() => _selectedClient = v ?? 1),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.emerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            onPressed: () {
                              final phone = '770000${_selectedClient.toString().padLeft(3, '0')}';
                              _switchUser(
                                type: 'client',
                                identity: phone,
                                password: 'demo2026',
                                roleTitle: 'العميل $_selectedClient (هاتف: $phone)',
                              );
                            },
                            child: const Text('دخول', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 4. مهندس النظام / SuperAdmin
                _buildRoleCard(
                  title: 'مهندس النظام (إدارة المكاتب والسيستم)',
                  subtitle: 'admin@mizan.com',
                  badge: 'SuperAdmin',
                  badgeColor: Colors.purpleAccent,
                  icon: Icons.admin_panel_settings_rounded,
                  onTap: () => _switchUser(
                    type: 'engineer',
                    identity: 'admin@mizan.com',
                    password: 'mizan2026',
                    roleTitle: 'مهندس النظام',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white.withAlpha(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withAlpha(20)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: badgeColor, size: 22),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Cairo'),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withAlpha(40),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: badgeColor.withAlpha(80)),
              ),
              child: Text(
                badge,
                style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              ),
            ),
          ],
        ),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[400], fontSize: 11)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.goldColor, size: 16),
        onTap: onTap,
      ),
    );
  }
}
