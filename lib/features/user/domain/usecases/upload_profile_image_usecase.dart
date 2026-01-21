import 'dart:io';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../repositories/storage_repository.dart';

class UploadProfileImageUseCase {
  final StorageRepository repository;
  UploadProfileImageUseCase(this.repository);

  Future<Either<Failure, String>> call(File imageFile, String userId) {
    return repository.uploadProfileImage(imageFile, userId);
  }
}
