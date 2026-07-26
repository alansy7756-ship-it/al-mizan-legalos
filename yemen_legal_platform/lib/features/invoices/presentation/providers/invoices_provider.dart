import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/invoice_models.dart';

class InvoicesProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Invoice> _invoices = [];
  bool _isLoading = false;
  String? _error;

  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalPending => _invoices
      .where((i) => i.status == 'sent' || i.status == 'draft' || i.status == 'pending')
      .fold(0, (sum, i) => sum + i.remaining);

  double get totalPaid => _invoices
      .where((i) => i.status == 'paid')
      .fold(0, (sum, i) => sum + i.paidAmount);

  double get totalOverdue => _invoices
      .where((i) => i.status == 'overdue')
      .fold(0, (sum, i) => sum + i.remaining);

  Future<void> fetchInvoices({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = status != null ? {'status': status} : null;
      final data = await _http.get(ApiEndpoints.invoices, queryParams: params);
      final results = data['results'] as List? ?? [];
      _invoices = results.map((j) => Invoice.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      debugPrint('InvoicesProvider.fetchInvoices error: $e');
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
