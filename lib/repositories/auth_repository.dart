
import '../models/user_profile.dart';

abstract class AuthRepository {
  Stream<UserProfile?> get authStateChanges;

  UserProfile? get currentUser;

  Future<UserProfile> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<UserProfile> login({
    required String email,
    required String password,
  });

  Future<UserProfile?> signInWithGoogle();

  Future<void> logout();

  Future<void> resetPassword(String email);

  Future<void> sendEmailVerification();

  Future<void> reloadUser();
}
