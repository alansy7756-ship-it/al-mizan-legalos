import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/extensions/context_extensions.dart';

class FirmSettingsScreen extends StatefulWidget {
  const FirmSettingsScreen({super.key});

  @override
  State<FirmSettingsScreen> createState() => _FirmSettingsScreenState();
}

class _FirmSettingsScreenState extends State<FirmSettingsScreen> {
  bool _notifications = true;
  bool _clientPortal = true;
  bool _autoReminders = false;
  late String _firmName;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _firmName = auth.currentFirm?['name'] as String? ?? 'المكتب';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MainScaffold(
      title: l10n.leadLawyerFirmSettings,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('معلومات المكتب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: _firmName,
                    decoration: const InputDecoration(labelText: 'اسم المكتب', prefixIcon: Icon(Icons.business_rounded)),
                    onChanged: (v) => setState(() => _firmName = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: InputDecoration(labelText: l10n.commonEmail, prefixIcon: Icon(Icons.email_rounded)),
                    initialValue: 'ahmed@law-firm.com',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: InputDecoration(labelText: l10n.commonPhone, prefixIcon: Icon(Icons.phone_rounded)),
                    initialValue: '+967 777 000 000',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الإعدادات العامة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SwitchListTile(
                    title: const Text('إشعارات البريد الإلكتروني'),
                    subtitle: const Text('استلام إشعارات عند إضافة مهمة جديدة'),
                    value: _notifications,
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                  SwitchListTile(
                    title: const Text('بوابة العميل'),
                    subtitle: const Text('تمكين العملاء من متابعة قضاياهم'),
                    value: _clientPortal,
                    onChanged: (v) => setState(() => _clientPortal = v),
                  ),
                  SwitchListTile(
                    title: const Text('تذكيرات تلقائية'),
                    subtitle: const Text('إرسال تذكيرات قبل المواعيد والجلسات'),
                    value: _autoReminders,
                    onChanged: (v) => setState(() => _autoReminders = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الباقة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.star, color: Colors.amber),
                    ),
                    title: const Text('الباقة الاحترافية Pro'),
                    subtitle: const Text('50 مستخدم - تخزين غير محدود - جميع الميزات'),
                    trailing: TextButton(onPressed: () {}, child: const Text('تغيير')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حفظ الإعدادات'), backgroundColor: Colors.green),
                );
              },
              child: Text(l10n.commonSave),
            ),
          ),
        ],
      ),
    );
  }
}
