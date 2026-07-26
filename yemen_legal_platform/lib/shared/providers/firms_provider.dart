import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/http_client.dart';

class FirmsProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Map<String, dynamic>> _firms = [];
  Map<String, dynamic>? _selectedFirm;
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get firms => _firms;
  Map<String, dynamic>? get selectedFirm => _selectedFirm;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchFirms({String? search}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = search != null ? <String, String>{'search': search} : null;
      final data = await _http.get(ApiEndpoints.firms, queryParams: params);
      final results = data['results'] as List? ?? [];
      _firms = results.cast<Map<String, dynamic>>();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchFirmDetail(int firmId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedFirm = await _http.get('${ApiEndpoints.firms}$firmId/');
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearSelection() {
    _selectedFirm = null;
    _error = null;
    notifyListeners();
  }
}
