import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/document_models.dart';

class DocumentsProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Document> _documents = [];
  bool _isLoading = false;
  String? _error;

  List<Document> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDocuments({int? caseId, int? clientId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (caseId != null) params['case'] = caseId.toString();
      if (clientId != null) params['client'] = clientId.toString();
      final data = await _http.get(ApiEndpoints.documents, queryParams: params.isNotEmpty ? params : null);
      final results = data['results'] as List? ?? [];
      _documents = results.map((j) => Document.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createDocument(Document doc, {int? caseId, int? clientId}) async {
    _error = null;
    try {
      final data = <String, dynamic>{
        'title': doc.title,
        'notes': doc.notes ?? '',
        'file_type': doc.fileType,
      };
      if (caseId != null) data['case'] = caseId;
      if (clientId != null) data['client'] = clientId;
      await _http.post(ApiEndpoints.documents, data: data);
      await fetchDocuments(caseId: caseId, clientId: clientId);
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = ErrorMessages.serverError;
      return false;
    }
  }

  Future<bool> uploadDocument({
    required File file,
    required String title,
    int? caseId,
    int? clientId,
    String? notes,
  }) async {
    _error = null;
    try {
      final fields = <String, String>{'title': title};
      if (caseId != null) fields['case'] = caseId.toString();
      if (clientId != null) fields['client'] = clientId.toString();
      if (notes != null) fields['notes'] = notes;
      await _http.uploadFile(ApiEndpoints.documents, file: file, fields: fields);
      await fetchDocuments(caseId: caseId, clientId: clientId);
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = ErrorMessages.serverError;
      return false;
    }
  }

  Future<File?> downloadDocument(Document doc, String savePath) async {
    try {
      final response = await _http.downloadFile('${ApiEndpoints.documents}${doc.id}/download/');
      final file = File(savePath);
      await file.writeAsBytes(response.bodyBytes);
      return file;
    } catch (e) {
      _error = 'فشل تحميل المستند';
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteDocument(int id) async {
    try {
      await _http.delete('${ApiEndpoints.documents}$id/');
      await fetchDocuments();
      return true;
    } catch (e) {
      _error = 'فشل حذف المستند';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
