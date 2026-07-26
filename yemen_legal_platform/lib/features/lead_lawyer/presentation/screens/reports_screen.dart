import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/dashboard_provider.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../shared/widgets/dialogs/export_dialog.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../invoices/presentation/providers/invoices_provider.dart';
import '../../../invoices/data/models/invoice_models.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _statusFilter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchFirmStats();
      context.read<InvoicesProvider>().fetchInvoices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firmName = auth.currentFirm?['name'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('المالية والتقارير'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'تصدير',
            onPressed: () => ExportDialog.show(
              context: context,
              title: 'تصدير التقارير',
              exportPath: '/exports/invoices/',
            ),
          ),
          const AppHomeButton(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<DashboardProvider>().fetchFirmStats();
          await context.read<InvoicesProvider>().fetchInvoices();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (firmName.isNotEmpty)
                _buildFirmHeader(firmName),
              const SizedBox(height: 16),
              Consumer<DashboardProvider>(
                builder: (context, dp, _) {
                  if (dp.isLoading) return const LoadingWidget();
                  if (dp.error != null) return ErrorDisplay(message: dp.error!, onRetry: dp.fetchFirmStats);
                  return _buildFinancialSummary(dp.firmStats);
                },
              ),
              const SizedBox(height: 16),
              Consumer<InvoicesProvider>(
                builder: (context, ip, _) {
                  if (ip.isLoading && ip.invoices.isEmpty) return const LoadingWidget();
                  if (ip.error != null && ip.invoices.isEmpty) return ErrorDisplay(message: ip.error!, onRetry: () => ip.fetchInvoices());
                  return Column(
                    children: [
                      _buildChart(ip),
                      const SizedBox(height: 16),
                      _buildInvoiceSection(ip),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFirmHeader(String name) {
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        gradient: const LinearGradient(colors: [AppTheme.goldColor, AppTheme.goldLight]),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withAlpha(25), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('التقرير المالي', style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialSummary(FirmStats? s) {
    if (s == null) return const SizedBox.shrink();
    return FadeIn(
      delayMs: 100,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'الملخص المالي'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _summaryCard('إيرادات مدفوعة', '${s.totalRevenue.toStringAsFixed(0)} ريال', Icons.check_circle_rounded, Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _summaryCard('مستحقات معلقة', '${s.pendingRevenue.toStringAsFixed(0)} ريال', Icons.schedule_rounded, Colors.orange)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _summaryCard('فواتير مدفوعة', '${s.paidInvoices}', Icons.receipt_rounded, AppTheme.goldColor)),
                const SizedBox(width: 10),
                Expanded(child: _summaryCard('إجمالي الفواتير', '${s.totalInvoices}', Icons.receipt_long_rounded, Colors.blueGrey)),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            _detailRow('القضايا النشطة', '${s.activeCases}', Icons.gavel_rounded, Colors.blue),
            const SizedBox(height: 6),
            _detailRow('إجمالي العملاء', '${s.totalClients}', Icons.people_rounded, Colors.teal),
            const SizedBox(height: 6),
            _detailRow('المهام', '${s.completedTasks} / ${s.totalTasks}', Icons.task_rounded, Colors.deepOrange),
            const SizedBox(height: 6),
            _detailRow('أعضاء الفريق', '${s.totalUsers}', Icons.group_rounded, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
        const Spacer(),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color)),
      ],
    );
  }

  Widget _buildChart(InvoicesProvider provider) {
    final paid = provider.totalPaid;
    final pending = provider.totalPending;
    final overdue = provider.totalOverdue;
    final total = paid + pending + overdue;

    return FadeIn(
      delayMs: 200,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'تحليل الإيرادات'),
            if (total > 0) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 28,
                  child: Row(
                    children: [
                      if (paid > 0) Flexible(flex: (paid / total * 100).round(), child: Container(color: Colors.green)),
                      if (pending > 0) Flexible(flex: (pending / total * 100).round(), child: Container(color: Colors.orange)),
                      if (overdue > 0) Flexible(flex: (overdue / total * 100).round(), child: Container(color: Colors.red)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _legendItem(Colors.green, 'مدفوعة', paid, total),
                  const SizedBox(width: 16),
                  _legendItem(Colors.orange, 'معلقة', pending, total),
                  const SizedBox(width: 16),
                  _legendItem(Colors.red, 'متأخرة', overdue, total),
                ],
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('لا توجد بيانات إيرادات', style: TextStyle(color: Colors.grey[400]))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label, double amount, double total) {
    final pct = total > 0 ? amount / total * 100 : 0.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text('$label ${pct.toStringAsFixed(0)}%', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
      ],
    );
  }

  Widget _buildInvoiceSection(InvoicesProvider provider) {
    final statusLabel = _statusFilter.isEmpty ? 'الكل' : switch (_statusFilter) {
      'paid' => 'مدفوعة',
      'pending' => 'معلقة',
      'overdue' => 'متأخرة',
      _ => _statusFilter,
    };

    return FadeIn(
      delayMs: 300,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'الفواتير - $statusLabel'),
            Align(alignment: Alignment.centerLeft, child: Text('${provider.invoices.length} فاتورة', style: TextStyle(fontSize: 11, color: Colors.grey[500]))),
            const SizedBox(height: 12),
            _buildFilterRow(provider),
            const SizedBox(height: 12),
            if (provider.invoices.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('لا توجد فواتير', style: TextStyle(color: Colors.grey[400]))),
              )
            else
              ...provider.invoices.asMap().entries.map((e) => _invoiceCard(e.value, e.key)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow(InvoicesProvider provider) {
    final filters = [
      ('الكل', ''),
      ('مدفوعة', 'paid'),
      ('معلقة', 'pending'),
      ('متأخرة', 'overdue'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = _statusFilter == f.$2;
          return Padding(
            padding: const EdgeInsets.only(left: 6),
            child: GestureDetector(
              onTap: () {
                setState(() => _statusFilter = f.$2);
                provider.fetchInvoices(status: f.$2.isNotEmpty ? f.$2 : null);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.primaryColor : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(f.$1, style: TextStyle(fontSize: 12, color: selected ? Colors.white : Colors.black87)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _invoiceCard(Invoice inv, int index) {
    return FadeIn(
      delayMs: 350 + index * 40,
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('#${inv.number}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(width: 8),
                if (inv.clientName != null)
                  Text(inv.clientName!, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const Spacer(),
                switch (inv.status) {
                  'paid' => const StatusBadge.green('مدفوعة'),
                  'pending' => const StatusBadge.amber('معلقة'),
                  'overdue' => const StatusBadge.red('متأخرة'),
                  _ => StatusBadge.grey(inv.status),
                },
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('${inv.amount.toStringAsFixed(0)} ريال', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
                const Spacer(),
                if (inv.remaining > 0)
                  Text('متبقي: ${inv.remaining.toStringAsFixed(0)} ريال', style: TextStyle(color: Colors.red[700], fontSize: 11)),
                if (inv.remaining == 0)
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
                const SizedBox(width: 4),
                if (inv.clientPhone != null)
                  WhatsAppUtils.whatsAppIconButton(
                    phone: inv.clientPhone!,
                    message: 'فاتورة رقم ${inv.number} بمبلغ ${inv.amount.toStringAsFixed(0)} ريال',
                  ),
              ],
            ),
            if (inv.dueDate != null) ...[
              const SizedBox(height: 4),
              Text('تاريخ الاستحقاق: ${inv.dueDate!.toString().substring(0, 10)}', style: TextStyle(color: Colors.grey[400], fontSize: 10)),
            ],
          ],
        ),
      ),
    );
  }
}
