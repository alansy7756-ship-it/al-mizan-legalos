import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../data/models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class ChatScreen extends StatelessWidget {
  final int conversationId;
  final String otherPartyName;

  const ChatScreen({
    super.key,
    required this.conversationId,
    this.otherPartyName = '',
  });

  @override
  Widget build(BuildContext context) {
    final userId = (context.read<AuthProvider>().user?['id'] as int?) ?? 1;
    return ChangeNotifierProvider(
      create: (_) => ChatProvider(conversationId: conversationId, currentUserId: userId),
      child: _ChatScreenBody(otherPartyName: otherPartyName),
    );
  }
}

class _ChatScreenBody extends StatefulWidget {
  final String otherPartyName;
  const _ChatScreenBody({required this.otherPartyName});

  @override
  State<_ChatScreenBody> createState() => _ChatScreenBodyState();
}

class _ChatScreenBodyState extends State<_ChatScreenBody> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(ChatProvider provider) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    provider.sendMessage(text);
    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(widget.otherPartyName.isEmpty ? l10n.chatTitle : widget.otherPartyName)),
      body: Consumer<ChatProvider>(
        builder: (context, provider, _) {
          if (provider.hasError && provider.messages.isEmpty) {
            return Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(l10n.aiNetworkError, style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(conversationId: provider.conversationId, otherPartyName: widget.otherPartyName),
                            ),
                          ),
                          child: Text(l10n.commonRetry),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          if (provider.isConnecting && provider.messages.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              if (!provider.isConnected && provider.messages.isNotEmpty)
                Container(
                  width: double.infinity,
                  color: Colors.orange[100],
                  padding: const EdgeInsets.all(8),
                  child: Text(l10n.aiNetworkError, textAlign: TextAlign.center, style: TextStyle(color: Colors.orange[900], fontSize: 12)),
                ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.messages.length,
                  itemBuilder: (context, index) {
                    final msg = provider.messages[index];
                    return _buildMessageBubble(msg, context);
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -1))],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            textDirection: TextDirection.rtl,
                            decoration: InputDecoration(
                              hintText: l10n.chatInputHint,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              filled: true,
                              fillColor: Colors.grey[100],
                            ),
                            onSubmitted: (_) => _sendMessage(provider),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: provider.isConnected ? Theme.of(context).primaryColor : Colors.grey,
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Colors.white, size: 18),
                            onPressed: provider.isConnected ? () => _sendMessage(provider) : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, BuildContext context) {
    return Align(
      alignment: msg.isMine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: msg.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!msg.isMine)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, right: 12),
                child: Text(msg.senderName, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: msg.isMine ? Theme.of(context).primaryColor : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: msg.isMine ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: msg.isMine ? const Radius.circular(4) : const Radius.circular(16),
                ),
              ),
              child: Text(
                msg.content,
                style: TextStyle(color: msg.isMine ? Colors.white : Colors.black87),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${msg.createdAt.hour}:${msg.createdAt.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                  ),
                  if (msg.isMine) ...[
                    const SizedBox(width: 4),
                    Icon(msg.isRead ? Icons.done_all : Icons.done, size: 12, color: msg.isRead ? Colors.blue : Colors.grey[400]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


