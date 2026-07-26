import 'package:flutter/material.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/invoice_models.dart';

class InvoiceDetailScreen extends StatefulWidget {
  final int invoiceId;
  const InvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  final HttpClient _http = HttpClient();
  Invoice? _invoice;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInvoice();
  }

  Future<void> _loadInvoice() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final data = await _http.get('${ApiEndpoints.invoices}${widget.invoiceId}/');
      setState(() { _invoice = Invoice.fromJson(data); });
    } on HttpException catch (e) {
      setState(() { _error = e.message; });
    } catch (e) {
      setState(() { _error = 'فشل تحميل الفاتورة'; });
    }
    if (mounted) setState(() { _isLoading = false; });
  }

  String _formatCurrency(double amount) {
    return '${amount.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ر.ي';
  }

  Future<void> _markAsPaid() async {
    try {
      await _http.patch('${ApiEndpoints.invoices}${widget.invoiceId}/', data: {
        'status': 'paid',
        'paid_date': DateTime.now().toIso8601String().substring(0, 10),
        'payment_method': 'cash',
      });
      await _loadInvoice();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل الفاتورة كمدفوعة')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل تحديث الفاتورة')));
    }
  }

  Future<void> _cancelInvoice() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء الفاتورة'),
        content: const Text('هل أنت متأكد من إلغاء هذه الفاتورة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('رجوع')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكید', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _http.patch('${ApiEndpoints.invoices}${widget.invoiceId}/', data: {'status': 'cancelled'});
        await _loadInvoice();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الفاتورة')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل إلغاء الفاتورة')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: [const AppHomeButton()],
        title: Text('فاتورة #${widget.invoiceId}'),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _error != null
              ? ErrorDisplay(message: _error!, onRetry: _loadInvoice)
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final inv = _invoice!;
    return RefreshIndicator(
      onRefresh: _loadInvoice,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(inv),
          const SizedBox(height: 16),
          _buildClientCard(inv),
          const SizedBox(height: 16),
          if (inv.caseName != null) ...[
            _buildCaseCard(inv),
            const SizedBox(height: 16),
          ],
          _buildItemsCard(inv),
          const SizedBox(height: 16),
          _buildPaymentCard(inv),
          const SizedBox(height: 24),
          if (inv.status == 'sent' || inv.status == 'overdue' || inv.status == 'draft')
            _buildActions(inv),
        ],
      ),
    );
  }

  Widget _buildHeader(Invoice inv) {
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text('#${inv.number}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                _statusBadge(inv.status),
              ],
            ),
            const SizedBox(height: 16),
            Text(_formatCurrency(inv.amount), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
            const SizedBox(height: 4),
            Text('إجمالي الفاتورة', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            if (inv.remaining > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.rose.withAlpha(15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.rose.withAlpha(50)),
                ),
                child: Text('المتبقي: ${_formatCurrency(inv.remaining)}', style: const TextStyle(color: AppTheme.rose, fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClientCard(Invoice inv) {
    return FadeIn(
      delayMs: 100,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'بيانات العميل'),
            if (inv.clientName != null) ...[
              _infoRow(Icons.person_rounded, inv.clientName!),
              if (inv.clientPhone != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone_rounded, size: 18, color: AppTheme.goldColor),
                    const SizedBox(width: 8),
                    Text(inv.clientPhone!, style: const TextStyle(fontSize: 14)),
                    const Spacer(),
                    SizedBox(
                      height: 36,
                      child: WhatsAppUtils.whatsAppButton(
                        phone: inv.clientPhone!,
                        message: 'فاتورة رقم ${inv.number} بمبلغ ${_formatCurrency(inv.amount)}',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCaseCard(Invoice inv) {
    return FadeIn(
      delayMs: 150,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'القضية المرتبطة'),
            _infoRow(Icons.folder_rounded, inv.caseName!),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.goldColor),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _buildItemsCard(Invoice inv) {
    return FadeIn(
      delayMs: 200,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'بنود الفاتورة'),
            if (inv.items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('لا توجد بنود', style: TextStyle(color: Colors.grey[500])),
              )
            else
              ...inv.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.description, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text('الكمية: ${item.quantity} × ${_formatCurrency(item.unitPrice)}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        ],
                      ),
                    ),
                    Text(_formatCurrency(item.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(_formatCurrency(inv.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.goldColor)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Invoice inv) {
    return FadeIn(
      delayMs: 250,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'معلومات الدفع'),
            if (inv.dueDate != null) ...[
              _infoRow(Icons.calendar_today_rounded, 'تاريخ الاستحقاق: ${inv.dueDate!.toString().substring(0, 10)}'),
              const SizedBox(height: 8),
            ],
            if (inv.paidDate != null) ...[
              _infoRow(Icons.check_circle_rounded, 'تاريخ الدفع: ${inv.paidDate!.toString().substring(0, 10)}'),
              const SizedBox(height: 8),
            ],
            if (inv.paymentMethod != null && inv.paymentMethod!.isNotEmpty) ...[
              _infoRow(Icons.payment_rounded, 'طريقة الدفع: ${_paymentMethodText(inv.paymentMethod!)}'),
              const SizedBox(height: 8),
            ],
            _infoRow(Icons.receipt_long_rounded, 'الحالة: ${_statusText(inv.status)}'),
            if (inv.description != null && inv.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(inv.description!, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }

  String _paymentMethodText(String method) {
    switch (method) {
      case 'cash': return 'نقداً';
      case 'bank': return 'تحويل بنكي';
      case 'cheque': return 'شيك';
      case 'other': return 'أخرى';
      default: return method;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'paid': return 'مدفوعة';
      case 'sent': return 'مرسلة';
      case 'overdue': return 'متأخرة';
      case 'draft': return 'مسودة';
      case 'cancelled': return 'ملغاة';
      default: return status;
    }
  }

  Widget _statusBadge(String status) {
    switch (status) {
      case 'paid': return const StatusBadge.green('مدفوعة');
      case 'sent': return const StatusBadge.amber('مرسلة');
      case 'overdue': return const StatusBadge.red('متأخرة');
      case 'draft': return const StatusBadge.grey('مسودة');
      case 'cancelled': return const StatusBadge(label: 'ملغاة', color: Colors.grey);
      default: return StatusBadge.grey(status);
    }
  }

  Widget _buildActions(Invoice inv) {
    return FadeIn(
      delayMs: 300,
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _markAsPaid,
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text('تسجيل كمدفوعة'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _cancelInvoice,
              icon: const Icon(Icons.cancel_rounded),
              label: const Text('إلغاء الفاتورة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.rose,
                side: const BorderSide(color: AppTheme.rose),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
