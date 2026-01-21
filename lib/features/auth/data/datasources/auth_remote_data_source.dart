import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/failure.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String email, String password, String displayName);
  Future<void> logout();
  Stream<UserModel?> get authStateChanges;
  Future<UserModel?> getCurrentUser();
  Future<void> updatePhotoUrl(String photoUrl); // New method
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl(this._firebaseAuth, this._firestore);

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          return UserModel.fromJson(doc.data()!);
        }
        return UserModel(
          uid: user.uid,
          email: user.email!,
          displayName: user.displayName ?? '',
          photoUrl: user.photoURL,
        );
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user;
      if (user == null) throw const ServerFailure('User not found');

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) {
        throw const ServerFailure('User data not found in database');
      }

      // Update presence
      await _firestore.collection('users').doc(user.uid).update({
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
      });

      return UserModel.fromJson(doc.data()!);
    } on FirebaseAuthException catch (e) {
      throw ServerFailure(e.message ?? 'Login failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserModel> register(String email, String password, String displayName) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final user = userCredential.user;
      if (user == null) throw const ServerFailure('Registration failed');

      await user.updateDisplayName(displayName);

      final newUser = UserModel(
        uid: user.uid,
        email: email,
        displayName: displayName,
        photoUrl: null,
        isOnline: true,
        lastSeen: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(newUser.toJson());
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw ServerFailure(e.message ?? 'Registration failed');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'isOnline': false,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }
      await _firebaseAuth.signOut();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data()!);
    }
    return null;
  }


  @override
  Future<void> updatePhotoUrl(String photoUrl) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw const AuthFailure('No user logged in');

      await user.updatePhotoURL(photoUrl);
      await _firestore.collection('users').doc(user.uid).update({'photoURL': photoUrl});
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
