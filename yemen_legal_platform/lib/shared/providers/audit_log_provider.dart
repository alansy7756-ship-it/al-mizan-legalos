import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/http_client.dart';

class AuditLogProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchLogs({String? model, String? action}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (model != null) params['model'] = model;
      if (action != null) params['action'] = action;
      final data = await _http.get(
        ApiEndpoints.auditLogs,
        queryParams: params.isNotEmpty ? params : null,
      );
      final results = data['results'] as List? ?? [];
      _logs = results.cast<Map<String, dynamic>>();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }
}
