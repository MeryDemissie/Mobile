import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/message_entity.dart';
import '../providers/chat_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String roomId;
  final String otherUserId;

  const ChatScreen({super.key, required this.roomId, required this.otherUserId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _messageController = TextEditingController();

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    ref.read(sendMessageUseCaseProvider)(
      widget.roomId,
      content,
      widget.otherUserId,
      currentUser.uid,
    );
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.roomId));
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with ${widget.otherUserId}'), // Ideally resolve name
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                 if (messages.isEmpty) {
                   return const Center(child: Text('Say hello!'));
                 }
                return ListView.builder(
                  reverse: true, // Show latest messages at bottom
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == currentUser?.uid;
                    
                    // Mark as read if not me and status is not read
                    if (!isMe && message.status != MessageStatus.read) {
                      // Using addPostFrameCallback to avoid build cycle issues or just fire and forget
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                         ref.read(markMessageAsReadUseCaseProvider)(widget.roomId, message.messageId);
                      });
                    }

                    return _buildMessageBubble(message, isMe);
                  },
                );
              },
              error: (err, stack) => Center(child: Text('Error: $err')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageEntity message, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? Theme.of(context).primaryColor : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormatter.formatMessageTime(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: isMe ? Colors.white70 : Colors.black54,
              ),
            ),
             if (isMe) ...[
              const SizedBox(height: 2),
              Icon(
                message.status == MessageStatus.read
                    ? Icons.done_all
                    : message.status == MessageStatus.delivered
                        ? Icons.done_all
                        : Icons.check,
                size: 14,
                color: message.status == MessageStatus.read
                    ? Colors.blue[100]
                    : Colors.white70,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
