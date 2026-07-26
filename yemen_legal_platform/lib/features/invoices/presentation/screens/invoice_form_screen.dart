import 'package:flutter/material.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/invoice_models.dart';

class InvoiceFormScreen extends StatefulWidget {
  final Invoice? invoice;
  const InvoiceFormScreen({super.key, this.invoice});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final HttpClient _http = HttpClient();
  bool _isSubmitting = false;

  late final TextEditingController _numberCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descCtrl;

  int? _selectedClientId;
  int? _selectedCaseId;
  String _status = 'draft';
  String _paymentMethod = '';
  DateTime? _dueDate;
  DateTime? _paidDate;
  List<_ItemEntry> _items = [];

  List<Map<String, dynamic>> _clients = [];
  List<Map<String, dynamic>> _cases = [];
  bool _loadingClients = true;
  bool _loadingCases = true;

  bool get _isEditing => widget.invoice != null;

  @override
  void initState() {
    super.initState();
    final inv = widget.invoice;
    _numberCtrl = TextEditingController(text: inv?.number ?? '');
    _amountCtrl = TextEditingController(text: inv?.amount.toString() ?? '');
    _descCtrl = TextEditingController(text: inv?.description ?? '');
    _selectedClientId = inv?.clientId;
    _selectedCaseId = inv?.caseId;
    _status = inv?.status ?? 'draft';
    _paymentMethod = inv?.paymentMethod ?? '';
    _dueDate = inv?.dueDate;
    _paidDate = inv?.paidDate;
    if (inv != null) {
      _items = inv.items.map((item) => _ItemEntry(
        description: item.description,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
      )).toList();
    }
    _loadClientsAndCases();
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadClientsAndCases() async {
    await Future.wait([_loadClients(), _loadCases()]);
  }

  Future<void> _loadClients() async {
    try {
      final data = await _http.get(ApiEndpoints.clients, queryParams: {'page_size': '200'});
      final results = data['results'] as List? ?? [];
      setState(() {
        _clients = results.cast<Map<String, dynamic>>();
        _loadingClients = false;
      });
    } catch (_) {
      setState(() => _loadingClients = false);
    }
  }

  Future<void> _loadCases() async {
    try {
      final data = await _http.get(ApiEndpoints.cases, queryParams: {'page_size': '200'});
      final results = data['results'] as List? ?? [];
      setState(() {
        _cases = results.cast<Map<String, dynamic>>();
        _loadingCases = false;
      });
    } catch (_) {
      setState(() => _loadingCases = false);
    }
  }

  Future<void> _pickDate(bool isDueDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isDueDate ? _dueDate : _paidDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) _dueDate = picked;
        else _paidDate = picked;
      });
    }
  }

  double _calculateTotal() {
    return _items.fold(0.0, (sum, item) => sum + (item.quantity * item.unitPrice));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى اختيار العميل')));
      return;
    }

    setState(() => _isSubmitting = true);

    final total = _calculateTotal();
    final body = <String, dynamic>{
      'client': _selectedClientId,
      'case': _selectedCaseId,
      'number': _numberCtrl.text.trim(),
      'amount': total,
      'status': _status,
      'description': _descCtrl.text.trim(),
      'payment_method': _paymentMethod,
      'items_data': _items.map((item) => {
        'description': item.description,
        'quantity': item.quantity,
        'unit_price': item.unitPrice,
      }).toList(),
    };
    if (_dueDate != null) body['due_date'] = _dueDate!.toIso8601String().substring(0, 10);
    if (_paidDate != null) body['paid_date'] = _paidDate!.toIso8601String().substring(0, 10);

    try {
      if (_isEditing) {
        await _http.put('${ApiEndpoints.invoices}${widget.invoice!.id}/', data: body);
      } else {
        await _http.post(ApiEndpoints.invoices, data: body);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEditing ? 'تم تحديث الفاتورة' : 'تم إنشاء الفاتورة بنجاح'),
          backgroundColor: AppTheme.emerald,
        ));
        Navigator.pop(context, true);
      }
    } on HttpException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.message),
          backgroundColor: AppTheme.rose,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فشل حفظ الفاتورة'), backgroundColor: AppTheme.rose));
      }
    }
    if (mounted) setState(() => _isSubmitting = false);
  }

  void _addItem() {
    setState(() => _items.add(_ItemEntry(description: '', quantity: 1, unitPrice: 0)));
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: [const AppHomeButton()],
        title: Text(_isEditing ? 'تعديل الفاتورة' : 'فاتورة جديدة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                child: Column(
                  children: [
                    _buildClientDropdown(),
                    const SizedBox(height: 16),
                    _buildCaseDropdown(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _numberCtrl,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(labelText: 'رقم الفاتورة *'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'الرقم مطلوب' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(labelText: 'الحالة'),
                      items: const [
                        DropdownMenuItem(value: 'draft', child: Text('مسودة')),
                        DropdownMenuItem(value: 'sent', child: Text('مرسلة')),
                        DropdownMenuItem(value: 'paid', child: Text('مدفوعة')),
                      ],
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _paymentMethod.isEmpty ? null : _paymentMethod,
                      decoration: const InputDecoration(labelText: 'طريقة الدفع'),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('اختر')),
                        DropdownMenuItem(value: 'cash', child: Text('نقداً')),
                        DropdownMenuItem(value: 'bank', child: Text('تحويل بنكي')),
                        DropdownMenuItem(value: 'cheque', child: Text('شيك')),
                        DropdownMenuItem(value: 'other', child: Text('أخرى')),
                      ],
                      onChanged: (v) => setState(() => _paymentMethod = v ?? ''),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildItemsSection(),
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  children: [
                    _buildDateField('تاريخ الاستحقاق', _dueDate, () => _pickDate(true)),
                    const SizedBox(height: 12),
                    _buildDateField('تاريخ الدفع', _paidDate, () => _pickDate(false)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      textDirection: TextDirection.rtl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'ملاحظات'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildTotalRow(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_isEditing ? 'حفظ التعديلات' : 'إنشاء الفاتورة'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClientDropdown() {
    return _loadingClients
        ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
        : DropdownButtonFormField<int>(
            value: _selectedClientId,
            decoration: const InputDecoration(labelText: 'العميل *'),
            items: _clients.map((c) => DropdownMenuItem<int>(
              value: c['id'] as int,
              child: Text('${c['name']} (${c['phone'] ?? ''})'),
            )).toList(),
            onChanged: (v) => setState(() => _selectedClientId = v),
          );
  }

  Widget _buildCaseDropdown() {
    return _loadingCases
        ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
        : DropdownButtonFormField<int>(
            value: _selectedCaseId,
            decoration: const InputDecoration(labelText: 'القضية (اختياري)'),
            items: [
              const DropdownMenuItem<int>(value: null, child: Text('بدون قضية')),
              ..._cases.map((c) => DropdownMenuItem<int>(
                value: c['id'] as int,
                child: Text('${c['title']} (${c['case_number'] ?? ''})'),
              )),
            ],
            onChanged: (v) => setState(() => _selectedCaseId = v),
          );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, size: 18, color: AppTheme.goldColor),
            const SizedBox(width: 8),
            Text(date != null ? date.toString().substring(0, 10) : 'اختر تاريخ'),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('بنود الفاتورة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إضافة بند'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.goldColor),
              ),
            ],
          ),
          const Divider(),
          if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text('لا توجد بنود. أضف بنداً جديداً', style: TextStyle(color: Colors.grey[500]))),
            )
          else
            ..._items.asMap().entries.map((entry) => _buildItemRow(entry.key, entry.value)),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الإجمالي:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(_formatCurrency(_calculateTotal()), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.goldColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(int index, _ItemEntry item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item.description,
              textDirection: TextDirection.rtl,
              decoration: const InputDecoration(labelText: 'الوصف', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              onChanged: (v) => item.description = v,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: TextFormField(
              initialValue: item.quantity.toString(),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(labelText: 'الكمية', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10)),
              onChanged: (v) => item.quantity = int.tryParse(v) ?? 1,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: TextFormField(
              initialValue: item.unitPrice.toString(),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(labelText: 'السعر', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10)),
              onChanged: (v) => item.unitPrice = double.tryParse(v) ?? 0,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: () => _removeItem(index),
            icon: const Icon(Icons.remove_circle_outline, color: AppTheme.rose, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow() {
    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('إجمالي الفاتورة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(_formatCurrency(_calculateTotal()), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return '${amount.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ر.ي';
  }
}

class _ItemEntry {
  String description;
  int quantity;
  double unitPrice;

  _ItemEntry({required this.description, required this.quantity, required this.unitPrice});
}
