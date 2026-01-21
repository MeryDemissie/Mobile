import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, String>> createChatRoom(String userId, String otherUserId) async {
    try {
      final roomId = await remoteDataSource.createChatRoom(userId, otherUserId);
      return Right(roomId);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<ChatRoomEntity>> getChatRooms(String userId) {
     return remoteDataSource.getChatRooms(userId);
  }

  @override
  Stream<List<MessageEntity>> getMessages(String roomId) {
    return remoteDataSource.getMessages(roomId);
  }

  @override
  Future<Either<Failure, void>> markMessageAsRead(String roomId, String messageId) async {
    try {
      await remoteDataSource.markMessageAsRead(roomId, messageId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage(String roomId, String message, String receiverId, String senderId) async {
    try {
      final messageModel = MessageModel(
        messageId: const Uuid().v4(),
        senderId: senderId,
        content: message,
        type: MessageType.text,
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
      );
      
      await remoteDataSource.sendMessage(roomId, messageModel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
