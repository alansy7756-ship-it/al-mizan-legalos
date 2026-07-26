import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/case_models.dart';

class CasesProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<CaseModel> _cases = [];
  CaseModel? _selectedCase;
  bool _isLoading = false;
  String? _error;

  List<CaseModel> get cases => _cases;
  CaseModel? get selectedCase => _selectedCase;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCases({String? status, String? stage}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (status != null) params['status'] = status;
      if (stage != null) params['stage'] = stage;
      final data = await _http.get(ApiEndpoints.cases, queryParams: params.isNotEmpty ? params : null);
      final results = data['results'] as List? ?? [];
      _cases = results.map((j) => CaseModel.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCaseDetail(int caseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get('${ApiEndpoints.cases}$caseId/');
      _selectedCase = CaseModel.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createCase(CaseModel caseItem) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.post(ApiEndpoints.cases, data: caseItem.toJson());
      _isLoading = false;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> updateCase(int caseId, CaseModel caseItem) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.put('${ApiEndpoints.cases}$caseId/', data: caseItem.toJson());
      _isLoading = false;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void clearSelection() {
    _selectedCase = null;
    _error = null;
    notifyListeners();
  }
}
