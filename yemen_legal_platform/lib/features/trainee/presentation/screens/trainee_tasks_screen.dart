import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../core/theme/app_animations.dart';

class TraineeTasksScreen extends StatefulWidget {
  const TraineeTasksScreen({super.key});

  @override
  State<TraineeTasksScreen> createState() => _TraineeTasksScreenState();
}

class _TraineeTasksScreenState extends State<TraineeTasksScreen> {
  final List<Map<String, dynamic>> _tasks = [
    {'title': 'مراجعة مستندات قضية رقم 123', 'priority': 'عالية', 'priorityColor': Colors.red, 'dueDate': '2026-06-01', 'status': 'قيد التنفيذ'},
    {'title': 'إعداد مذكرة قانونية لقضية 456', 'priority': 'متوسطة', 'priorityColor': Colors.orange, 'dueDate': '2026-06-05', 'status': 'جديد'},
    {'title': 'تحديث جدول جلسات المحكمة', 'priority': 'منخفضة', 'priorityColor': Colors.green, 'dueDate': '2026-06-10', 'status': 'مكتمل'},
    {'title': 'طباعة ملفات القضايا', 'priority': 'متوسطة', 'priorityColor': Colors.orange, 'dueDate': '2026-05-30', 'status': 'قيد التنفيذ'},
    {'title': 'إرسال مستندات للمحكمة', 'priority': 'عالية', 'priorityColor': Colors.red, 'dueDate': '2026-05-28', 'status': 'متأخر'},
  ];

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.traineeTodayTasks)),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _tasks.length,
          itemBuilder: (context, index) {
            final t = _tasks[index];
            final done = t['status'] == 'مكتمل';
            return FadeIn(
              delayMs: index * 60,
              child: GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Icon(
                    done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: done ? Colors.green : Colors.grey[400],
                    size: 24,
                  ),
                  title: Text(
                    t['title'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? Colors.grey : null,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(t['dueDate'] as String, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                        const SizedBox(width: 12),
                        _priorityBadge(t['priority'] as String, t['priorityColor'] as Color),
                      ],
                    ),
                  ),
                  trailing: _statusBadge(t['status'] as String),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _priorityBadge(String priority, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(6)),
      child: Text(priority, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _statusBadge(String status) {
    switch (status) {
      case 'مكتمل':
        return const StatusBadge.green('مكتمل');
      case 'متأخر':
        return const StatusBadge.red('متأخر');
      default:
        return const StatusBadge.amber('قيد التنفيذ');
    }
  }
}


