import 'package:flutter/material.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../core/theme/app_animations.dart';

class TraineeCasesScreen extends StatefulWidget {
  const TraineeCasesScreen({super.key});

  @override
  State<TraineeCasesScreen> createState() => _TraineeCasesScreenState();
}

class _TraineeCasesScreenState extends State<TraineeCasesScreen> {
  final List<Map<String, dynamic>> _cases = [
    {'number': '2025/123', 'client': 'محمد أحمد', 'court': 'محكمة صنعاء الابتدائية', 'status': 'نشط', 'statusColor': Colors.green},
    {'number': '2025/456', 'client': 'علي حسن', 'court': 'محكمة استئناف عدن', 'status': 'جلسة قريبة', 'statusColor': Colors.orange},
    {'number': '2025/789', 'client': 'فاطمة سعيد', 'court': 'محكمة تعز الابتدائية', 'status': 'مكتمل', 'statusColor': Colors.blue},
    {'number': '2025/101', 'client': 'خالد عبدالله', 'court': 'محكمة الحديدة', 'status': 'معلق', 'statusColor': Colors.grey},
  ];

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.traineeAssignedCases)),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _cases.length,
          itemBuilder: (context, index) {
            final c = _cases[index];
            final status = c['status'] as String;
            return FadeIn(
              delayMs: index * 60,
              child: GlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: (c['statusColor'] as Color).withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.gavel_rounded, color: c['statusColor'] as Color, size: 22),
                  ),
                  title: Text('قضية رقم ${c['number']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('الموكل: ${c['client']}', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      Text('المحكمة: ${c['court']}', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                  trailing: _buildStatusBadge(status),
                  isThreeLine: true,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'نشط':
        return const StatusBadge.green('نشط');
      case 'جلسة قريبة':
        return const StatusBadge.amber('جلسة قريبة');
      case 'مكتمل':
        return const StatusBadge.green('مكتمل');
      default:
        return const StatusBadge.grey('معلق');
    }
  }
}


