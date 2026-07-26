import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../features/tasks/presentation/providers/tasks_provider.dart';
import '../../../../features/tasks/data/models/task_models.dart';
import '../../../../features/cases/presentation/providers/cases_provider.dart';

class TraineeDashboardScreen extends StatefulWidget {
  const TraineeDashboardScreen({super.key});

  @override
  State<TraineeDashboardScreen> createState() => _TraineeDashboardScreenState();
}

class _TraineeDashboardScreenState extends State<TraineeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksProvider>().fetchTasks();
      context.read<CasesProvider>().fetchCases();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return MainScaffold(
      title: context.l10n.traineeDashboard,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(slideOffset: const Offset(0, 0.06), child: _buildHeader(context, auth)),
            const SizedBox(height: 20),
            FadeIn(delayMs: 100, slideOffset: const Offset(0, 0.06), child: _buildTodayTasks(context)),
            const SizedBox(height: 20),
            FadeIn(delayMs: 200, slideOffset: const Offset(0, 0.06), child: _buildMyCases(context)),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF26A69A), Color(0xFF1B8D80)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: const Color(0xFF26A69A).withAlpha(50), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً، ${auth.user?['first_name'] as String? ?? auth.user?['email'] as String? ?? 'متدرّب'}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  auth.currentFirm?['name'] as String? ?? 'المكتب القانوني',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [const Color(0xFF26A69A).withAlpha(20), const Color(0xFF26A69A).withAlpha(8)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('متدرّب', style: TextStyle(color: Color(0xFF26A69A), fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayTasks(BuildContext context) {
    return Consumer<TasksProvider>(
      builder: (context, tp, _) {
        final myTasks = tp.tasks.where((t) => t.status != TaskStatus.done).take(5).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: context.l10n.traineeTodayTasks,
              actionLabel: 'عرض الكل',
              actionIcon: Icons.arrow_forward_ios_rounded,
              onAction: () => context.push('/tasks'),
            ),
            GlassCard(
              padding: const EdgeInsets.all(4),
              child: tp.isLoading
                  ? const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()))
                  : myTasks.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(child: Text('لا توجد مهام حالية', style: TextStyle(color: Colors.grey[500]))),
                        )
                      : Column(
                          children: myTasks.map((t) => ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            leading: Icon(
                              Icons.radio_button_unchecked_rounded,
                              color: Colors.grey[400],
                            ),
                            title: Text(t.titleAr, style: const TextStyle(fontSize: 14)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: t.priority == TaskPriority.high
                                    ? AppTheme.rose.withAlpha(20)
                                    : t.priority == TaskPriority.medium
                                        ? AppTheme.amber.withAlpha(20)
                                        : AppTheme.emerald.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.priority == TaskPriority.high ? 'عالية' : t.priority == TaskPriority.medium ? 'متوسطة' : 'منخفضة',
                                style: TextStyle(fontSize: 10,
                                  color: t.priority == TaskPriority.high ? AppTheme.rose
                                      : t.priority == TaskPriority.medium ? AppTheme.amber : AppTheme.emerald,
                                  fontWeight: FontWeight.w600),
                              ),
                            ),
                          )).toList(),
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMyCases(BuildContext context) {
    return Consumer<CasesProvider>(
      builder: (context, cp, _) {
        final myCases = cp.cases.take(5).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: context.l10n.traineeAssignedCases,
              actionLabel: 'عرض الكل',
              actionIcon: Icons.arrow_forward_ios_rounded,
              onAction: () => context.push('/trainee/cases'),
            ),
            GlassCard(
              padding: const EdgeInsets.all(4),
              child: cp.isLoading
                  ? const SizedBox(height: 60, child: Center(child: CircularProgressIndicator()))
                  : myCases.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(child: Text('لا توجد قضايا', style: TextStyle(color: Colors.grey[500]))),
                        )
                      : Column(
                          children: myCases.map((c) => ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            leading: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [AppTheme.goldColor.withAlpha(20), AppTheme.goldColor.withAlpha(8)],
                                  begin: Alignment.topLeft, end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 20),
                            ),
                            title: Text(c.titleAr.length > 30 ? '${c.titleAr.substring(0, 30)}...' : c.titleAr,
                              style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text(c.caseNumber, style: const TextStyle(fontSize: 12)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.status == 'open'
                                    ? AppTheme.emerald.withAlpha(20)
                                    : Colors.grey.withAlpha(20),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                c.status == 'open' ? context.l10n.commonActive : c.status,
                                style: TextStyle(fontSize: 11,
                                  color: c.status == 'open' ? AppTheme.emerald : Colors.grey[600],
                                  fontWeight: FontWeight.w600),
                              ),
                            ),
                          )).toList(),
                        ),
            ),
          ],
        );
      },
    );
  }
}
