import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/chat_models.dart';

class ChatProvider extends ChangeNotifier {
  final int conversationId;
  final int currentUserId;

  ChatProvider({required this.conversationId, this.currentUserId = 1}) {
    _loadHistory();
    _connect();
  }

  final HttpClient _http = HttpClient();

  WebSocketChannel? _channel;
  final List<ChatMessage> _messages = [];
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _hasError = false;
  String _errorMessage = '';
  StreamSubscription? _subscription;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;

  Future<void> _loadHistory() async {
    try {
      final data = await _http.get(
        ApiEndpoints.chatMessages,
        queryParams: {'conversation': conversationId.toString()},
      );
      final results = data['results'] as List? ?? data as List? ?? [];
      final history = results
          .map((j) => ChatMessage.fromJson(j as Map<String, dynamic>, currentUserId: currentUserId))
          .toList();
      _messages.addAll(history);
      notifyListeners();
    } catch (_) {
    }
  }

  void _connect() {
    _isConnecting = true;
    _hasError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('${AppConstants.wsBaseUrl}/chat/$conversationId/'),
      );

      _subscription = _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
      );

      _isConnected = true;
      _isConnecting = false;
      notifyListeners();
    } catch (e) {
      _isConnecting = false;
      _hasError = true;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _onMessage(dynamic data) {
    try {
      final json = jsonDecode(data as String) as Map<String, dynamic>;
      final message = ChatMessage.fromJson(json, currentUserId: currentUserId);
      _messages.add(message);
      notifyListeners();
    } catch (_) {}
  }

  void _onError(dynamic error) {
    _isConnected = false;
    _hasError = true;
    _errorMessage = error.toString();
    notifyListeners();
  }

  void _onDone() {
    _isConnected = false;
    notifyListeners();
    _reconnect();
  }

  void _reconnect() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!_isConnected) _connect();
    });
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty || !_isConnected) return;

    final payload = jsonEncode({
      'content': text,
      'sender': currentUserId,
      'conversation': conversationId,
    });

    _channel?.sink.add(payload);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _channel?.sink.close();
    super.dispose();
  }
}
