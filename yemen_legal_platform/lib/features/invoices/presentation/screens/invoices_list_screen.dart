import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../shared/widgets/dialogs/export_dialog.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/invoices_provider.dart';
import '../../data/models/invoice_models.dart';

class InvoicesListScreen extends StatefulWidget {
  const InvoicesListScreen({super.key});

  @override
  State<InvoicesListScreen> createState() => _InvoicesListScreenState();
}

class _InvoicesListScreenState extends State<InvoicesListScreen> {
  String _statusFilter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoicesProvider>().fetchInvoices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.invoicesTitle),
        actions: [
          const AppHomeButton(), 
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppTheme.goldColor),
            tooltip: 'تصدير',
            onPressed: () => ExportDialog.show(
              context: context,
              title: 'تصدير الفواتير',
              exportPath: '/exports/invoices/',
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/invoices/add'),
        backgroundColor: AppTheme.goldColor,
        foregroundColor: AppTheme.primaryDarker,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text('فاتورة جديدة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'Cairo')),
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryDarker],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : null,
        child: Consumer<InvoicesProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.invoices.isEmpty) return const LoadingWidget();
            if (provider.error != null && provider.invoices.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchInvoices());

            return RefreshIndicator(
              onRefresh: () => provider.fetchInvoices(),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildSummaryCards(provider),
                  const SizedBox(height: 20),
                  _buildChart(provider),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        context.l10n.invoicesTitle,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                      ),
                      const Spacer(),
                      _buildFilterRow(provider),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (provider.invoices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          context.l10n.invoicesNoInvoices,
                          style: const TextStyle(fontSize: 14, color: Colors.white54, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  else
                    ...provider.invoices.asMap().entries.map((e) => _invoiceCard(context, e.value, e.key)),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCards(InvoicesProvider provider) {
    return FadeIn(
      slideOffset: const Offset(0, 0.04),
      child: Row(
        children: [
          Expanded(child: _summaryCard(context.l10n.invoicesTotalPaid, _formatCurrency(provider.totalPaid), AppTheme.emerald, Icons.check_circle_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _summaryCard(context.l10n.invoicesTotalPending, _formatCurrency(provider.totalPending), AppTheme.goldColor, Icons.pending_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _summaryCard(context.l10n.invoicesTotalOverdue, _formatCurrency(provider.totalOverdue), Colors.redAccent, Icons.warning_rounded)),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String amount, Color color, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withAlpha(20), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color, fontFamily: 'Cairo'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[400]), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildChart(InvoicesProvider provider) {
    final paid = provider.totalPaid;
    final pending = provider.totalPending;
    final overdue = provider.totalOverdue;
    final total = paid + pending + overdue;

    if (total == 0) return const SizedBox.shrink();

    final paidPct = paid / total;
    final pendingPct = pending / total;
    final overduePct = overdue / total;

    return FadeIn(
      delayMs: 100,
      slideOffset: const Offset(0, 0.04),
      child: GlassCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: context.l10n.invoicesChartTitle),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 20,
                child: Row(
                  children: [
                    if (paidPct > 0) Flexible(flex: (paidPct * 100).round(), child: Container(color: AppTheme.emerald)),
                    if (pendingPct > 0) Flexible(flex: (pendingPct * 100).round(), child: Container(color: AppTheme.goldColor)),
                    if (overduePct > 0) Flexible(flex: (overduePct * 100).round(), child: Container(color: Colors.redAccent)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _legendItem(AppTheme.emerald, context.l10n.invoicesPaid, paidPct),
                _legendItem(AppTheme.goldColor, context.l10n.invoicesPending, pendingPct),
                _legendItem(Colors.redAccent, context.l10n.invoicesOverdue, overduePct),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label, double pct) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          '$label ${(pct * 100).toStringAsFixed(0)}%',
          style: TextStyle(fontSize: 11, color: Colors.grey[300], fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
        ),
      ],
    );
  }

  Widget _buildFilterRow(InvoicesProvider provider) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _filterChip(context.l10n.commonAll, '', _statusFilter, provider),
        const SizedBox(width: 6),
        _filterChip(context.l10n.invoicesPaid, 'paid', _statusFilter, provider),
        const SizedBox(width: 6),
        _filterChip(context.l10n.invoicesPending, 'pending', _statusFilter, provider),
      ],
    );
  }

  Widget _filterChip(String label, String value, String current, InvoicesProvider provider) {
    final selected = current == value;
    return GestureDetector(
      onTap: () {
        setState(() => _statusFilter = value);
        provider.fetchInvoices(status: value.isNotEmpty ? value : null);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppTheme.goldColor : Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.goldColor : Colors.white.withAlpha(20),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected ? AppTheme.primaryDarker : Colors.white70,
            fontFamily: 'Cairo',
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return '${amount.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ر.ي';
  }

  Widget _statusBadge(String status) {
    switch (status) {
      case 'paid':
        return const StatusBadge.green('مدفوع');
      case 'pending':
      case 'sent':
        return const StatusBadge.amber('معلق');
      case 'overdue':
        return const StatusBadge.red('متأخر');
      case 'draft':
        return const StatusBadge.grey('مسودة');
      default:
        return StatusBadge.grey(status);
    }
  }

  Widget _invoiceCard(BuildContext context, Invoice inv, int index) {
    return FadeIn(
      delayMs: 100 + index * 40,
      slideOffset: const Offset(0, 0.05),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          onTap: () => context.push('/invoices/${inv.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.goldColor.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.goldColor.withAlpha(35)),
                    ),
                    child: Text(
                      '#${inv.number}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.goldColor, fontFamily: 'Cairo'),
                    ),
                  ),
                  const Spacer(),
                  _statusBadge(inv.status),
                ],
              ),
              const SizedBox(height: 10),
              if (inv.clientName != null) ...[
                Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      inv.clientName!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              if (inv.caseName != null) ...[
                Row(
                  children: [
                    const Icon(Icons.gavel_rounded, size: 14, color: AppTheme.goldColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        inv.caseName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const Divider(color: Colors.white10),
              const SizedBox(height: 6),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatCurrency(inv.amount),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.goldColor, fontFamily: 'Cairo'),
                      ),
                      if (inv.dueDate != null)
                        Text(
                          'تاريخ الاستحقاق: ${inv.dueDate!.toString().substring(0, 10)}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 10),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (inv.remaining > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.red.withAlpha(40)),
                      ),
                      child: Text(
                        'المتبقي: ${_formatCurrency(inv.remaining)}',
                        style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                      ),
                    ),
                  if (inv.remaining == 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.emerald.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_rounded, color: AppTheme.emerald, size: 14),
                          SizedBox(width: 4),
                          Text('مكتمل', style: TextStyle(color: AppTheme.emerald, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  if (inv.clientPhone != null) ...[
                    const SizedBox(width: 8),
                    WhatsAppUtils.whatsAppIconButton(
                      phone: inv.clientPhone!,
                      message: 'مرحباً، تفاصيل فاتورة رقم ${inv.number} بمبلغ ${_formatCurrency(inv.amount)}',
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
