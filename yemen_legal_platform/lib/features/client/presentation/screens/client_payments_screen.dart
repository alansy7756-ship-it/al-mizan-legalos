import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../core/theme/app_animations.dart';

class ClientPaymentsScreen extends StatelessWidget {
  const ClientPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final invoices = [
      {'number': 'INV-2026-001', 'amount': 150000, 'paid': 150000, 'status': 'مدفوع', 'statusColor': Colors.green, 'date': '2026-01-15'},
      {'number': 'INV-2026-002', 'amount': 200000, 'paid': 100000, 'status': 'معلق', 'statusColor': Colors.orange, 'date': '2026-03-01'},
      {'number': 'INV-2026-003', 'amount': 350000, 'paid': 0, 'status': 'متأخر', 'statusColor': Colors.red, 'date': '2026-04-10'},
      {'number': 'INV-2026-004', 'amount': 100000, 'paid': 100000, 'status': 'مدفوع', 'statusColor': Colors.green, 'date': '2026-05-05'},
    ];

    final totalPaid = invoices.fold<double>(0, (sum, inv) => sum + (inv['paid'] as int));
    final totalDue = invoices.fold<double>(0, (sum, inv) => sum + (inv['amount'] as int) - (inv['paid'] as int));

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.invoicesTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(
              child: Row(
                children: [
                  Expanded(child: _summaryCard('إجمالي المدفوع', '$totalPaid ريال', Colors.green, Icons.check_circle_rounded)),
                  const SizedBox(width: 12),
                  Expanded(child: _summaryCard('المتبقي', '$totalDue ريال', Colors.red, Icons.warning_rounded)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('الفواتير', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...invoices.asMap().entries.map((e) {
              final i = e.key;
              final inv = e.value;
              final status = inv['status'] as String;
              return FadeIn(
                delayMs: 100 + i * 60,
                child: GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(inv['number'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (status == 'مدفوع')
                            const StatusBadge.green('مدفوع')
                          else if (status == 'معلق')
                            const StatusBadge.amber('معلق')
                          else
                            const StatusBadge.red('متأخر'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('${inv['amount']} ريال', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if ((inv['amount'] as int) - (inv['paid'] as int) > 0)
                            Text('المتبقي: ${(inv['amount'] as int) - (inv['paid'] as int)} ريال', style: TextStyle(color: Colors.red[700], fontSize: 12)),
                          if ((inv['amount'] as int) - (inv['paid'] as int) == 0)
                            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 18),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('تاريخ الاستحقاق: ${inv['date']}', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            Center(
              child: WhatsAppUtils.whatsAppButton(
                phone: '967771027922',
                message: 'السلام عليكم، أود الاستفسار عن فواتيري',
                label: 'استفسر عن الفواتير عبر واتساب',
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String amount, Color color, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }
}


