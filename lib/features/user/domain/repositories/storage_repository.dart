import 'dart:io';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';

abstract class StorageRepository {
  Future<Either<Failure, String>> uploadProfileImage(File imageFile, String userId);
}
