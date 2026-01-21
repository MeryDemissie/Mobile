import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/storage_repository_impl.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../domain/usecases/upload_profile_image_usecase.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// Firebase Provider
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

// Repository Provider
final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  return StorageRepositoryImpl(ref.read(firebaseStorageProvider));
});

// UseCase Provider
final uploadProfileImageUseCaseProvider = Provider((ref) {
  return UploadProfileImageUseCase(ref.read(storageRepositoryProvider));
});

enum ProfileStatus { initial, loading, success, error }

class ProfileController extends StateNotifier<AsyncValue<void>> {
  final UploadProfileImageUseCase _uploadProfileImageUseCase;
  // We need access to AuthRepository to update photoUrl, referencing the provider from logic or passing it
  // Ideally usecases should be composed. But for simplicity, I'll access the repo provider via ref in the UI or pass usecase here.
  // Wait, I can't easily access other providers inside StateNotifier without ref passed or Locator.
  // I will modify the controller to take a function or usecase for updating profile.
  // Actually, I can just use the AuthController for updating profile potentially? 
  // No, separate concerns. I'll pass the auth repo or a new UpdateProfileUseCase.
  
  // Let's create a temporary solution: The controller will handle upload and then call auth update.
  // Since I didn't create 'UpdatePhotoUrlUseCase', I'll do it in the UI or create it now.
  // Better to be clean: I'll access the repository directly here since I didn't make a UseCase for UpdatePhotoUrl specifically in its own file (it's method on AuthRepo).
  
  final Ref _ref;

  ProfileController(this._ref, this._uploadProfileImageUseCase) : super(const AsyncData(null));

  Future<void> uploadProfileImage(dynamic imageFile, String userId) async {
    state = const AsyncValue.loading();
    
    // 1. Upload Image
    final result = await _uploadProfileImageUseCase(imageFile, userId);
    
    result.fold(
      (l) => state = AsyncValue.error(l.message, StackTrace.current),
      (downloadUrl) async {
        // 2. Update Auth/User Profile
        final authRepo = _ref.read(authRepositoryProvider);
        final updateResult = await authRepo.updatePhotoUrl(downloadUrl);
        
        updateResult.fold(
          (l) => state = AsyncValue.error(l.message, StackTrace.current),
          (r) => state = const AsyncValue.data(null),
        );
      },
    );
  }
}

final profileControllerProvider = StateNotifierProvider<ProfileController, AsyncValue<void>>((ref) {
  return ProfileController(
    ref,
    ref.read(uploadProfileImageUseCaseProvider),
  );
});
