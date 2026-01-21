import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import 'entities/message_entity.dart';
import 'entities/chat_room_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, void>> sendMessage(String roomId, String message, String receiverId, String senderId);
  Stream<List<MessageEntity>> getMessages(String roomId);
  Stream<List<ChatRoomEntity>> getChatRooms(String userId);
  Future<Either<Failure, String>> createChatRoom(String userId, String otherUserId);
  Future<Either<Failure, void>> markMessageAsRead(String roomId, String messageId);
}
