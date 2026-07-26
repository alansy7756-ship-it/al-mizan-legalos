import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../domain/entities/login_request.dart';
import '../models/firm_model.dart';

class AuthRemoteDataSource {
  final HttpClient _http = HttpClient();

  Future<Map<String, dynamic>> login(LoginRequest request) async {
    return await _http.post(ApiEndpoints.login, data: request.toJson());
  }

  Future<Map<String, dynamic>> register(
      Map<String, dynamic> userData) async {
    return await _http.post(ApiEndpoints.register, data: userData);
  }

  Future<Map<String, dynamic>> refreshToken(String refresh) async {
    return await _http.post(ApiEndpoints.refresh, data: {'refresh': refresh});
  }

  Future<void> logout() async {
    await _http.post(ApiEndpoints.logout);
  }

  Future<List<FirmModel>> getFirms() async {
    final data = await _http.get(ApiEndpoints.firms);
    final list = data['results'] as List? ?? [data];
    return list
        .map((e) => FirmModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
