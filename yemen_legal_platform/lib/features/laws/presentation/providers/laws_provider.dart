import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/law_models.dart';

class LawsProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Law> _laws = [];
  List<Article> _searchResults = [];
  Law? _selectedLaw;
  Article? _selectedArticle;
  bool _isLoading = false;
  String? _error;
  List<Law> get laws => _laws;
  List<Article> get searchResults => _searchResults;
  Law? get selectedLaw => _selectedLaw;
  Article? get selectedArticle => _selectedArticle;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchLaws({String? category, int? year}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (category != null) params['category'] = category;
      if (year != null) params['year'] = year.toString();

      final data = await _http.get(ApiEndpoints.laws, queryParams: params.isNotEmpty ? params : null);
      final results = data['results'] as List? ?? [];
      _laws = results.map((j) => Law.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchLawDetail(int lawId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get('${ApiEndpoints.laws}$lawId/');
      _selectedLaw = Law.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchArticleDetail(int articleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get('${ApiEndpoints.articles}$articleId/');
      _selectedArticle = Article.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get(ApiEndpoints.search, queryParams: {'q': query});
      final articles = data['articles'] as List? ?? [];
      _searchResults = articles.map((j) => Article.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearSelection() {
    _selectedLaw = null;
    _selectedArticle = null;
    _error = null;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    _error = null;
    notifyListeners();
  }
}
