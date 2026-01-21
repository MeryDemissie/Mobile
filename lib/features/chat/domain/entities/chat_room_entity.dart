import 'package:equatable/equatable.dart';

class ChatRoomEntity extends Equatable {
  final String roomId;
  final List<String> participantIds;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  const ChatRoomEntity({
    required this.roomId,
    required this.participantIds,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  @override
  List<Object?> get props => [roomId, participantIds, lastMessage, lastMessageTime, unreadCount];
}
