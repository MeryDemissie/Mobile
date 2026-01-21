import 'package:equatable/equatable.dart';

enum MessageType { text, image }
enum MessageStatus { sent, delivered, read }

class MessageEntity extends Equatable {
  final String messageId;
  final String senderId;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final MessageStatus status;

  const MessageEntity({
    required this.messageId,
    required this.senderId,
    required this.content,
    required this.type,
    required this.timestamp,
    required this.status,
  });

  @override
  List<Object?> get props => [messageId, senderId, content, type, timestamp, status];
}
