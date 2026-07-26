class ChatMessage {
  final int id;
  final String content;
  final bool isMine;
  final String senderName;
  final DateTime createdAt;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.isMine,
    this.senderName = '',
    required this.createdAt,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {required int currentUserId}) {
    final senderId = json['sender'] as int? ?? 0;
    return ChatMessage(
      id: json['id'] as int,
      content: json['content'] as String? ?? '',
      isMine: senderId == currentUserId,
      senderName: json['sender_name'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
    );
  }
}

class Conversation {
  final int id;
  final String? caseName;
  final int? caseId;
  final String otherPartyName;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isActive;

  const Conversation({
    required this.id,
    this.caseName,
    this.caseId,
    required this.otherPartyName,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isActive = true,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int,
      caseName: json['case_name'] as String?,
      caseId: json['case'] as int?,
      otherPartyName: json['other_party_name'] as String? ?? '',
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null ? DateTime.tryParse(json['last_message_at'] as String) : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}
