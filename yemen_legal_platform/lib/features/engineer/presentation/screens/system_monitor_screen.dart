import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_animations.dart';

class SystemMonitorScreen extends StatelessWidget {
  const SystemMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MainScaffold(
      title: l10n.engineerMonitorTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildServerStatus(context),
            const SizedBox(height: 16),
            _buildResourceUsage(context),
            const SizedBox(height: 16),
            _buildActiveConnections(context),
          ],
        ),
      ),
    );
  }

  Widget _buildServerStatus(BuildContext context) {
    final l10n = context.l10n;
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.monitor_heart_rounded, color: Colors.green),
                const SizedBox(width: 8),
                Text(l10n.monitorServerStatus, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(l10n.commonActive, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _MetricRow(label: 'وقت التشغيل', value: 'يعمل'),
            _MetricRow(label: 'إصدار Django', value: '6.x'),
            _MetricRow(label: 'إصدار Python', value: '3.x'),
            _MetricRow(label: 'قاعدة البيانات', value: 'SQLite (تطوير) / PostgreSQL (إنتاج)'),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceUsage(BuildContext context) {
    final l10n = context.l10n;
    return FadeIn(
      delayMs: 100,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(l10n.monitorResourceUsage, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('مؤشرات تقديرية', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
            const SizedBox(height: 16),
            _ResourceBar(label: l10n.monitorCpu, used: 15, total: 100, color: Colors.green),
            const SizedBox(height: 12),
            _ResourceBar(label: l10n.monitorMemory, used: 180, total: 2048, color: Colors.blue, unit: 'MB'),
            const SizedBox(height: 12),
            _ResourceBar(label: l10n.monitorStorage, used: 0.8, total: 20, color: Colors.orange, unit: 'GB'),
            const SizedBox(height: 12),
            _ResourceBar(label: 'قاعدة البيانات', used: 12, total: 500, color: Colors.purple, unit: 'MB'),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveConnections(BuildContext context) {
    final l10n = context.l10n;
    return FadeIn(
      delayMs: 200,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(l10n.monitorActiveConnections, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.go('/engineer'),
                  label: const Text('تحديث'),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MetricRow(label: 'مكاتب نشطة', value: '--'),
            _MetricRow(label: 'مستخدمين aktiv', value: '--'),
            _MetricRow(label: 'اتصالات WebSocket', value: '--'),
            _MetricRow(label: 'حالة النظام', value: 'جيد'),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ResourceBar extends StatelessWidget {
  final String label;
  final double used;
  final double total;
  final Color color;
  final String unit;

  const _ResourceBar({
    required this.label,
    required this.used,
    required this.total,
    required this.color,
    this.unit = '%',
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (used / total * 100).clamp(0, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text('$used / $total $unit', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 8,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              percentage > 80 ? Colors.red : percentage > 50 ? Colors.orange : color,
            ),
          ),
        ),
      ],
    );
  }
}
