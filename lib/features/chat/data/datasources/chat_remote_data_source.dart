import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/failure.dart';
import '../models/message_model.dart';
import '../models/chat_room_model.dart';
import '../../domain/entities/message_entity.dart';

abstract class ChatRemoteDataSource {
  Future<void> sendMessage(String roomId, MessageModel message);
  Stream<List<MessageModel>> getMessages(String roomId);
  Stream<List<ChatRoomModel>> getChatRooms(String userId);
  Future<String> createChatRoom(String userId, String otherUserId);
  Future<void> markMessageAsRead(String roomId, String messageId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;

  ChatRemoteDataSourceImpl(this._firestore);

  @override
  Future<void> sendMessage(String roomId, MessageModel message) async {
    try {
      final roomRef = _firestore.collection('rooms').doc(roomId);
      final messageRef = roomRef.collection('messages').doc(message.messageId);

      await _firestore.runTransaction((transaction) async {
        transaction.set(messageRef, message.toJson());
        transaction.update(roomRef, {
          'lastMessage': message.content,
          'lastMessageTime': message.timestamp, // Ensure this is timestamp
        });
      });
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Stream<List<MessageModel>> getMessages(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Stream<List<ChatRoomModel>> getChatRooms(String userId) {
    return _firestore
        .collection('rooms')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatRoomModel.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<String> createChatRoom(String userId, String otherUserId) async {
    try {
      // Check if room already exists
      final querySnapshot = await _firestore
          .collection('rooms')
          .where('participants', arrayContains: userId)
          .get();

      for (var doc in querySnapshot.docs) {
        final participants = List<String>.from(doc.data()['participants']);
        if (participants.contains(otherUserId)) {
          return doc.id;
        }
      }

      // Create new room
      final docRef = _firestore.collection('rooms').doc();
      final room = ChatRoomModel(
        roomId: docRef.id,
        participantIds: [userId, otherUserId],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
      );

      await docRef.set(room.toJson());
      return docRef.id;
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
    }
  }

  @override
  Future<void> markMessageAsRead(String roomId, String messageId) async {
    try {
      await _firestore
          .collection('rooms')
          .doc(roomId)
          .collection('messages')
          .doc(messageId)
          .update({'status': 'read'});
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
