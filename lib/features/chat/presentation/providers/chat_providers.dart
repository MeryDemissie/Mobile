import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/chat_remote_data_source.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/usecases/mark_message_read_usecase.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// DataSource Provider
final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSourceImpl(ref.read(firestoreProvider));
});

// Repository Provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(ref.read(chatRemoteDataSourceProvider));
});

// UseCase Providers
final sendMessageUseCaseProvider = Provider((ref) => SendMessageUseCase(ref.read(chatRepositoryProvider)));
final getMessagesUseCaseProvider = Provider((ref) => GetMessagesUseCase(ref.read(chatRepositoryProvider)));
final getChatRoomsUseCaseProvider = Provider((ref) => GetChatRoomsUseCase(ref.read(chatRepositoryProvider)));
final createChatRoomUseCaseProvider = Provider((ref) => CreateChatRoomUseCase(ref.read(chatRepositoryProvider)));
final markMessageAsReadUseCaseProvider = Provider((ref) => MarkMessageAsReadUseCase(ref.read(chatRepositoryProvider)));

// State Providers
final chatRoomsProvider = StreamProvider.autoDispose<List<ChatRoomEntity>>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null) return const Stream.empty();
  return ref.read(getChatRoomsUseCaseProvider)(user.uid);
});

final messagesProvider = StreamProvider.family.autoDispose<List<MessageEntity>, String>((ref, roomId) {
  return ref.read(getMessagesUseCaseProvider)(roomId);
});
