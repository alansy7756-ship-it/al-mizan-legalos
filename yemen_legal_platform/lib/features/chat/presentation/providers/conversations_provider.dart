import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/chat_models.dart';

class ConversationsProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<Conversation> _conversations = [];
  bool _isLoading = false;
  bool _hasError = false;
  int? _currentUserId;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  int get unreadCount => _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  Future<void> fetchConversations({int? currentUserId}) async {
    _currentUserId = currentUserId;
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      final data = await _http.get(ApiEndpoints.chatConversations);
      final results = data['results'] as List? ?? data as List? ?? [];
      _conversations = results
          .map((j) => _parseConversation(j as Map<String, dynamic>))
          .whereType<Conversation>()
          .toList();
    } catch (_) {
      _hasError = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  Conversation? _parseConversation(Map<String, dynamic> json) {
    try {
      final participants = json['participants'] as List? ?? [];
      final otherPartyName = participants
          .where((p) => p is Map && p['id'] != _currentUserId)
          .map((p) => (p as Map)['name'] as String? ?? '')
          .firstOrNull ?? '';

      Map<String, dynamic>? lastMsg;
      if (json['last_message'] is Map) {
        lastMsg = json['last_message'] as Map<String, dynamic>;
      }

      return Conversation(
        id: json['id'] as int,
        caseName: json['subject'] as String?,
        caseId: json['case'] as int?,
        otherPartyName: otherPartyName,
        lastMessage: lastMsg?['content'] as String?,
        lastMessageAt: lastMsg?['created_at'] != null
            ? DateTime.tryParse(lastMsg!['created_at'] as String)
            : null,
        unreadCount: 0,
        isActive: true,
      );
    } catch (_) {
      return null;
    }
  }

  void markAsRead(int conversationId) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx == -1) return;
    _conversations[idx] = Conversation(
      id: _conversations[idx].id,
      caseName: _conversations[idx].caseName,
      caseId: _conversations[idx].caseId,
      otherPartyName: _conversations[idx].otherPartyName,
      lastMessage: _conversations[idx].lastMessage,
      lastMessageAt: _conversations[idx].lastMessageAt,
      isActive: _conversations[idx].isActive,
    );
    notifyListeners();
  }
}
