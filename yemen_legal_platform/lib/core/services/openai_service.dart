import 'dart:async';

import '../network/http_client.dart';

class OpenAIService {
  final HttpClient _http = HttpClient();

  Future<String> sendMessage(String message) async {
    try {
      final data = await _http.post(
        '/ai/chat/',
        data: {'message': message},
      );
      return data['content'] as String? ?? 'No response';
    } on HttpException catch (e) {
      if (e.message.contains('API_KEY_MISSING') || e.statusCode == 503) {
        throw Exception('API_KEY_MISSING');
      }
      if (e.message.contains('API_KEY_INVALID') || e.statusCode == 502) {
        throw Exception('API_KEY_INVALID');
      }
      if (e.statusCode == 429) {
        throw Exception('API_RATE_LIMIT');
      }
      if (e.message.contains('timed out') || e.statusCode == 504) {
        throw Exception('API_TIMEOUT');
      }
      rethrow;
    } on TimeoutException {
      throw Exception('API_TIMEOUT');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('NETWORK_ERROR');
    }
  }
}
