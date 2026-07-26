import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/staff_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<StaffProvider>().fetchStaff(firmId: auth.currentFirm?['id'] as int?);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firmName = auth.currentFirm?['name'] as String? ?? 'المكتب';
    return MainScaffold(
      title: 'الإعدادات',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(firmName),
            const SizedBox(height: 24),
            _buildInfoSection(context, auth),
            const SizedBox(height: 20),
            _buildBackupSection(context),
            const SizedBox(height: 20),
            _buildUsersSection(context),
            const SizedBox(height: 20),
            _buildSecuritySection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Row(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: AppTheme.goldColor.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.settings, color: AppTheme.goldColor, size: 22),
        ),
        const SizedBox(width: 14),
        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context, AuthProvider auth) {
    return _sectionCard(
      Icons.info_outline,
      'بيانات المكتب',
      [
        _infoRow('اسم المكتب', auth.currentFirm?['name'] as String? ?? '--'),
        _infoRow('البريد', auth.user?['email'] as String? ?? '--'),
        _infoRow('الدور', auth.user?['role'] as String? ?? '--'),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text('$label: ', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildBackupSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_download, color: Color(0xFF1565C0), size: 20),
              const SizedBox(width: 8),
              const Text('النسخ الاحتياطي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download, size: 18),
              label: const Text('تحميل نسخة كاملة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1565C0),
                side: const BorderSide(color: Color(0xFF1565C0)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.restore, size: 18),
              label: const Text('استعادة نسخة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE65100),
                side: const BorderSide(color: Color(0xFFE65100)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersSection(BuildContext context) {
    return Consumer<StaffProvider>(
      builder: (context, sp, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.people, color: Color(0xFF2E7D32), size: 20),
                      const SizedBox(width: 8),
                      const Text('المستخدمين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/lead-lawyer/staff'),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('إدارة', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (sp.isLoading)
                const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()))
              else if (sp.staff.isEmpty)
                Text('لا يوجد مستخدمين', style: TextStyle(color: Colors.grey[500], fontSize: 12))
              else
                ...sp.staff.take(5).map((u) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: u.role == 'lead_lawyer' ? Colors.blue[100] : Colors.grey[100],
                    child: Text(u.fullName.isNotEmpty ? u.fullName[0] : '?', style: TextStyle(fontSize: 12, color: u.role == 'lead_lawyer' ? Colors.blue[800] : Colors.grey[600])),
                  ),
                  title: Text(u.fullName, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(u.roleName, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                  trailing: Text(u.role, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                  dense: true,
                )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSecuritySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline, color: Color(0xFF6A1B9A), size: 20),
              const SizedBox(width: 8),
              const Text('الأمان', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.password, size: 18),
              label: const Text('تغيير كلمة المرور'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6A1B9A),
                side: const BorderSide(color: Color(0xFF6A1B9A)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(IconData icon, String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.goldColor, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
