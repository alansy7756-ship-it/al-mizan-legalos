import 'package:equatable/equatable.dart';

enum UserRole {
  engineer,
  leadLawyer,
  trainee,
  client,
}

class UserModel extends Equatable {
  final int id;
  final String email;
  final String? firstName;
  final String? lastName;
  final UserRole role;
  final bool isActive;
  final int? firmId;
  final String? firmName;

  const UserModel({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.role = UserRole.client,
    this.isActive = true,
    this.firmId,
    this.firmName,
  });

  String get fullName {
    if (firstName != null && lastName != null) return '$firstName $lastName';
    if (firstName != null) return firstName!;
    return email;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      role: _parseRole(json['role'] as String? ?? 'client'),
      isActive: json['is_active'] as bool? ?? true,
      firmId: json['firm_id'] as int?,
      firmName: json['firm_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'role': role.name,
      'is_active': isActive,
      'firm_id': firmId,
      'firm_name': firmName,
    };
  }

  static UserRole _parseRole(String role) {
    switch (role) {
      case 'engineer':
        return UserRole.engineer;
      case 'lead_lawyer':
        return UserRole.leadLawyer;
      case 'trainee':
        return UserRole.trainee;
      default:
        return UserRole.client;
    }
  }

  @override
  List<Object?> get props => [id, email, role, isActive, firmId];
}
