import 'package:event_pass/modules/auth/model/user_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:event_pass/shared/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth, FirestoreService? service})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _service = service ?? FirestoreService();

  final FirebaseAuth _firebaseAuth;
  final FirestoreService _service;

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'User tidak ditemukan.',
        );
      }

      final profile = await getUserProfile(firebaseUser.uid);

      if (profile == null) {
        throw NetworkFailure(
          'Akun tidak memiliki data profil/role. Hubungi admin untuk mengaktifkan akun.',
        );
      }

      return profile;
    } on FirebaseAuthException catch (e) {
      throw NetworkFailure.fromException(e);
    } catch (e) {
      if (e is NetworkFailure) rethrow;
      throw NetworkFailure.fromException(e);
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final data = await _service.getDocument(FirestorePaths.users, uid);
    if (data == null) return null;

    final user = UserModel.fromJson(data);
    user.id = data['_docId'] ?? uid;
    return user;
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
