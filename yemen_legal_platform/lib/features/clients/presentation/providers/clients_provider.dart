import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/client_models.dart';

class ClientsProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Client> _clients = [];
  Client? _selectedClient;
  bool _isLoading = false;
  String? _error;

  List<Client> get clients => _clients;
  Client? get selectedClient => _selectedClient;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchClients({String? query}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = query != null ? {'search': query} : null;
      final data = await _http.get(ApiEndpoints.clients, queryParams: params);
      final results = data['results'] as List? ?? [];
      _clients = results.map((j) => Client.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchClientDetail(int clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.get('${ApiEndpoints.clients}$clientId/');
      _selectedClient = Client.fromJson(data);
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createClient(Client client) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.post(ApiEndpoints.clients, data: client.toJson());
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

  Future<bool> updateClient(int clientId, Client client) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.put('${ApiEndpoints.clients}$clientId/', data: client.toJson());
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

  Future<bool> deleteClient(int clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.delete('${ApiEndpoints.clients}$clientId/');
      _clients.removeWhere((c) => c.id == clientId);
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
    _selectedClient = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
