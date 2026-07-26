import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';

class StaffMember {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final bool isActive;
  final int? firmId;
  final String? firmName;

  StaffMember({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.isActive,
    this.firmId,
    this.firmName,
  });

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      role: json['role'] as String? ?? 'client',
      isActive: json['is_active'] as bool? ?? true,
      firmId: json['firm_id'] as int?,
      firmName: json['firm_name'] as String?,
    );
  }

  String get fullName {
    if (firstName.isEmpty && lastName.isEmpty) return email;
    return '$firstName $lastName'.trim();
  }

  String get roleName {
    switch (role) {
      case 'lead_lawyer': return 'محامٍ رئيسي';
      case 'trainee': return 'متدرّب';
      case 'engineer': return 'مهندس';
      case 'admin_staff': return 'موظف إداري';
      case 'client': return 'عميل';
      default: return role;
    }
  }
}

class StaffProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<StaffMember> _staff = [];
  bool _isLoading = false;
  String? _error;

  List<StaffMember> get staff => _staff;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchStaff({int? firmId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (firmId != null) params['firm'] = firmId.toString();
      final data = await _http.get(
        ApiEndpoints.users,
        queryParams: params.isNotEmpty ? params : null,
      );
      final results = data['results'] as List? ?? [];
      _staff = results.map((j) => StaffMember.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }
}
