import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../repositories/chat_repository.dart';

class MarkMessageAsReadUseCase {
  final ChatRepository repository;
  MarkMessageAsReadUseCase(this.repository);

  Future<Either<Failure, void>> call(String roomId, String messageId) {
    return repository.markMessageAsRead(roomId, messageId);
  }
}
