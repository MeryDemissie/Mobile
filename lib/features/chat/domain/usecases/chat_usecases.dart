import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../repositories/chat_repository.dart';
import '../entities/message_entity.dart';
import '../entities/chat_room_entity.dart';

class SendMessageUseCase {
  final ChatRepository repository;
  SendMessageUseCase(this.repository);

  Future<Either<Failure, void>> call(String roomId, String message, String receiverId, String senderId) {
    return repository.sendMessage(roomId, message, receiverId, senderId);
  }
}

class GetMessagesUseCase {
  final ChatRepository repository;
  GetMessagesUseCase(this.repository);

  Stream<List<MessageEntity>> call(String roomId) {
    return repository.getMessages(roomId);
  }
}

class GetChatRoomsUseCase {
  final ChatRepository repository;
  GetChatRoomsUseCase(this.repository);

  Stream<List<ChatRoomEntity>> call(String userId) {
    return repository.getChatRooms(userId);
  }
}

class CreateChatRoomUseCase {
  final ChatRepository repository;
  CreateChatRoomUseCase(this.repository);

  Future<Either<Failure, String>> call(String userId, String otherUserId) {
    return repository.createChatRoom(userId, otherUserId);
  }
}
