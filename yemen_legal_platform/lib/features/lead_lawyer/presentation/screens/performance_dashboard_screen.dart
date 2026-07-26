import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/dashboard_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';


class PerformanceDashboardScreen extends StatefulWidget {
  const PerformanceDashboardScreen({super.key});

  @override
  State<PerformanceDashboardScreen> createState() => _PerformanceDashboardScreenState();
}

class _PerformanceDashboardScreenState extends State<PerformanceDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchFirmStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firmName = auth.currentFirm?['name'] as String? ?? 'المكتب';
    return MainScaffold(
      title: 'نظرة عامة',
      body: Consumer<DashboardProvider>(
        builder: (context, dp, _) {
          if (dp.isLoading) return const LoadingWidget();
          if (dp.error != null) return ErrorDisplay(message: dp.error!, onRetry: dp.fetchFirmStats);
          final s = dp.firmStats;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(firmName),
                const SizedBox(height: 20),
                _buildSmartConsultation(context),
                const SizedBox(height: 20),
                if (s != null) _buildStatsRow(s.totalCases, s.totalClients, s.totalTasks, s.totalInvoices),
                const SizedBox(height: 20),
                if (s != null) _buildCaseDistribution(s.activeCases, s.closedCases),
                const SizedBox(height: 20),
                if (s != null) _buildMonthlyPerformance(s.totalRevenue, s.pendingRevenue),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String name) {
    return FadeIn(
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.dashboard_rounded, color: AppTheme.goldColor, size: 22),
          ),
          const SizedBox(width: 14),
          Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(20)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text('نشط', style: TextStyle(fontSize: 11, color: Colors.green[700])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartConsultation(BuildContext context) {
    return FadeIn(
      delayMs: 100,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        gradient: const LinearGradient(colors: [AppTheme.goldColor, AppTheme.goldLight]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white.withAlpha(25), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                const Text('استشارة ذكية', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            _consultationItem('ما هي إجراءات رفع دعوى تعويض للضرر؟', Icons.chat_bubble_outline_rounded),
            const SizedBox(height: 8),
            _consultationItem('صياغة عقد عمل موحد للموظفين', Icons.description_outlined),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.white.withAlpha(20), borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.trending_up_rounded, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text('استشارة الأسبوع', style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _consultationItem(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withAlpha(180), size: 14),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 12))),
      ],
    );
  }

  Widget _buildStatsRow(int cases, int clients, int tasks, int invoices) {
    return Row(
      children: [
        Expanded(child: _miniStatCard(Icons.gavel, 'إجمالي القضايا', '$cases', const Color(0xFF1565C0))),
        const SizedBox(width: 10),
        Expanded(child: _miniStatCard(Icons.people, 'العملاء', '$clients', const Color(0xFF2E7D32))),
        const SizedBox(width: 10),
        Expanded(child: _miniStatCard(Icons.task, 'المهام', '$tasks', const Color(0xFFE65100))),
        const SizedBox(width: 10),
        Expanded(child: _miniStatCard(Icons.receipt, 'الفواتير', '$invoices', const Color(0xFF6A1B9A))),
      ],
    );
  }

  Widget _miniStatCard(IconData icon, String label, String value, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildCaseDistribution(int active, int closed) {
    return FadeIn(
      delayMs: 200,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'توزيع القضايا'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                        child: Center(child: Text('$active', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)))),
                      ),
                      const SizedBox(height: 4),
                      Text('نشطة', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                ),
                Container(width: 1, height: 50, color: Colors.grey[200]),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                        child: Center(child: Text('$closed', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)))),
                      ),
                      const SizedBox(height: 4),
                      Text('منتهية', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyPerformance(double revenue, double pending) {
    return FadeIn(
      delayMs: 300,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'الأداء الشهري'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _perfItem('الإيرادات', '${revenue.toStringAsFixed(0)}', Icons.trending_up_rounded, Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _perfItem('مستحقات', '${pending.toStringAsFixed(0)}', Icons.schedule_rounded, Colors.orange)),
                const SizedBox(width: 10),
                Expanded(child: _perfItem('القضايا الجديدة', '0', Icons.add_circle_outline_rounded, Colors.blue)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _perfItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
      ],
    );
  }
}
