import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/http_client.dart';

class FirmStats {
  final int totalCases;
  final int activeCases;
  final int closedCases;
  final int totalClients;
  final int newClients30d;
  final int totalInvoices;
  final int paidInvoices;
  final int totalTasks;
  final int completedTasks;
  final int totalUsers;
  final double totalRevenue;
  final double pendingRevenue;

  FirmStats({
    required this.totalCases,
    required this.activeCases,
    required this.closedCases,
    required this.totalClients,
    required this.newClients30d,
    required this.totalInvoices,
    required this.paidInvoices,
    required this.totalTasks,
    required this.completedTasks,
    required this.totalUsers,
    required this.totalRevenue,
    required this.pendingRevenue,
  });

  factory FirmStats.fromJson(Map<String, dynamic> json) {
    final cases = json['cases'] as Map<String, dynamic>? ?? {};
    final clients = json['clients'] as Map<String, dynamic>? ?? {};
    final invoices = json['invoices'] as Map<String, dynamic>? ?? {};
    final tasks = json['tasks'] as Map<String, dynamic>? ?? {};
    final users = json['users'] as Map<String, dynamic>? ?? {};
    return FirmStats(
      totalCases: cases['total'] as int? ?? 0,
      activeCases: cases['active'] as int? ?? 0,
      closedCases: cases['closed'] as int? ?? 0,
      totalClients: clients['total'] as int? ?? 0,
      newClients30d: clients['new_last_30_days'] as int? ?? 0,
      totalInvoices: invoices['total'] as int? ?? 0,
      paidInvoices: invoices['paid'] as int? ?? 0,
      totalTasks: tasks['total'] as int? ?? 0,
      completedTasks: tasks['completed'] as int? ?? 0,
      totalUsers: users['total'] as int? ?? 0,
      totalRevenue: (invoices['total_revenue'] as num?)?.toDouble() ?? 0.0,
      pendingRevenue: (invoices['pending_revenue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SystemStats {
  final int totalFirms;
  final int activeFirms;
  final int totalUsers;
  final int totalCases;
  final int activeCases;
  final double totalRevenue;
  final List<double> monthlyRevenue;

  SystemStats({
    required this.totalFirms,
    required this.activeFirms,
    required this.totalUsers,
    required this.totalCases,
    required this.activeCases,
    required this.totalRevenue,
    required this.monthlyRevenue,
  });

  factory SystemStats.fromJson(Map<String, dynamic> json) {
    final firms = json['firms'] as Map<String, dynamic>? ?? {};
    final users = json['users'] as Map<String, dynamic>? ?? {};
    final cases = json['cases'] as Map<String, dynamic>? ?? {};
    final revenue = json['revenue'] as Map<String, dynamic>? ?? {};
    final monthly = (revenue['monthly'] as List?)?.cast<double>() ?? [];
    return SystemStats(
      totalFirms: firms['total'] as int? ?? 0,
      activeFirms: firms['active'] as int? ?? 0,
      totalUsers: users['total'] as int? ?? 0,
      totalCases: cases['total'] as int? ?? 0,
      activeCases: cases['active'] as int? ?? 0,
      totalRevenue: (revenue['total'] as num?)?.toDouble() ?? 0.0,
      monthlyRevenue: monthly,
    );
  }
}

class DashboardProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  FirmStats? _firmStats;
  SystemStats? _systemStats;
  bool _isLoading = false;
  String? _error;

  FirmStats? get firmStats => _firmStats;
  SystemStats? get systemStats => _systemStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchFirmStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get(ApiEndpoints.firmStats);
      _firmStats = FirmStats.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchSystemStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get(ApiEndpoints.systemStats);
      _systemStats = SystemStats.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }
}
