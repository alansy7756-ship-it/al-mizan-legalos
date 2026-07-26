import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../../../features/cases/data/models/case_models.dart';

class ClientPortalProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  Map<String, dynamic>? _profile;
  List<CaseModel> _myCases = [];
  Map<int, CaseModel> _caseDetails = {};
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get profile => _profile;
  List<CaseModel> get myCases => _myCases;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void clearError() { _error = null; notifyListeners(); }

  Future<void> fetchProfile() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final data = await _http.get('${ApiEndpoints.clients}portal/profile/');
      _profile = data;
    } on HttpException catch (e) { _error = e.message; }
    catch (e) { _error = ErrorMessages.serverError; }
    _isLoading = false; notifyListeners();
  }

  Future<void> fetchMyCases() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final data = await _http.get('${ApiEndpoints.clients}portal/my_cases/');
      _myCases = (data['results'] as List? ?? data as List? ?? [])
          .map((j) => CaseModel.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) { _error = e.message; }
    catch (e) { _error = ErrorMessages.serverError; }
    _isLoading = false; notifyListeners();
  }

  Future<void> fetchCaseDetail(int caseId) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final data = await _http.get('${ApiEndpoints.clients}portal/$caseId/case_detail/');
      _caseDetails[caseId] = CaseModel.fromJson(data);
    } on HttpException catch (e) { _error = e.message; }
    catch (e) { _error = ErrorMessages.serverError; }
    _isLoading = false; notifyListeners();
  }

  CaseModel? getCaseDetail(int caseId) => _caseDetails[caseId];
}
