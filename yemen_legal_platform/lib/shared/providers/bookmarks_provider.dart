import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../features/laws/data/models/law_models.dart';

class BookmarksProvider extends ChangeNotifier {
  final Set<int> _bookmarkedArticleIds = {};
  List<Article> _bookmarkedArticles = [];
  bool _isLoading = false;

  Set<int> get bookmarkedIds => Set.unmodifiable(_bookmarkedArticleIds);
  List<Article> get bookmarkedArticles => _bookmarkedArticles;
  bool get isLoading => _isLoading;

  bool isBookmarked(int articleId) => _bookmarkedArticleIds.contains(articleId);

  Future<void> loadBookmarks() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.keyBookmarks);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<int>();
      _bookmarkedArticleIds.addAll(list);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyBookmarks, jsonEncode(_bookmarkedArticleIds.toList()));
  }

  Future<void> toggleBookmark(int articleId) async {
    if (_bookmarkedArticleIds.contains(articleId)) {
      _bookmarkedArticleIds.remove(articleId);
    } else {
      _bookmarkedArticleIds.add(articleId);
    }
    await saveBookmarks();
    notifyListeners();
  }

  Future<void> refreshBookmarkedArticles(List<Article> allArticles) async {
    _bookmarkedArticles = allArticles.where((a) => _bookmarkedArticleIds.contains(a.id)).toList();
    notifyListeners();
  }

  void setBookmarkedArticles(List<Article> articles) {
    _bookmarkedArticles = articles;
    notifyListeners();
  }
}
