class Client {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? idNumber;
  final String? address;
  final String? notes;
  final int casesCount;
  final double totalPaid;
  final double totalDue;
  final bool isActive;
  final String createdAt;
  final String? updatedAt;

  const Client({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.idNumber,
    this.address,
    this.notes,
    this.casesCount = 0,
    this.totalPaid = 0,
    this.totalDue = 0,
    this.isActive = true,
    this.createdAt = '',
    this.updatedAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      idNumber: json['id_number'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      casesCount: json['cases_count'] as int? ?? 0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      totalDue: (json['total_due'] as num?)?.toDouble() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    'id_number': idNumber,
    'address': address,
    'notes': notes,
    'is_active': isActive,
  };
}
