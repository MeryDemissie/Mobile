import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import 'entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(String email, String password, String displayName);
  Future<Either<Failure, void>> logout();
  Stream<UserEntity?> get authStateChanges;
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<Either<Failure, void>> updatePhotoUrl(String photoUrl); // New method
}
