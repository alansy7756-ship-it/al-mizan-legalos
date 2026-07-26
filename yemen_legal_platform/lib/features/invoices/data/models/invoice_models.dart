class InvoiceItemModel {
  final int id;
  final String description;
  final int quantity;
  final double unitPrice;
  final double total;

  const InvoiceItemModel({
    this.id = 0,
    required this.description,
    this.quantity = 1,
    this.unitPrice = 0,
    this.total = 0,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'description': description,
    'quantity': quantity,
    'unit_price': unitPrice,
    'total': total,
  };
}

class Invoice {
  final int id;
  final String number;
  final String? caseName;
  final int? caseId;
  final String? clientName;
  final int? clientId;
  final String? clientPhone;
  final double amount;
  final double paidAmount;
  final double remaining;
  final String status;
  final String? description;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? paidDate;
  final String? paymentMethod;
  final List<InvoiceItemModel> items;

  const Invoice({
    required this.id,
    required this.number,
    this.caseName,
    this.caseId,
    this.clientName,
    this.clientId,
    this.clientPhone,
    this.amount = 0,
    this.paidAmount = 0,
    this.remaining = 0,
    this.status = 'pending',
    this.description,
    required this.createdAt,
    this.dueDate,
    this.paidDate,
    this.paymentMethod,
    this.items = const [],
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>?)
            ?.map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return Invoice(
      id: json['id'] as int,
      number: json['number'] as String? ?? '',
      caseName: json['case_name'] as String?,
      caseId: json['case'] as int?,
      clientName: json['client_name'] as String?,
      clientId: json['client'] as int?,
      clientPhone: json['client_phone'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      remaining: (json['remaining'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'pending',
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      dueDate: json['due_date'] != null ? DateTime.tryParse(json['due_date'] as String) : null,
      paidDate: json['paid_date'] != null ? DateTime.tryParse(json['paid_date'] as String) : null,
      paymentMethod: json['payment_method'] as String?,
      items: itemsList,
    );
  }
}
