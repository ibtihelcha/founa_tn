
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;

  AuthRepositoryImpl({AuthService? authService})
      : _authService = authService ?? AuthService();

  UserProfile? _convert(User? user) {
    if (user == null) return null;
    return UserProfile.fromFirebaseUser(user);
  }

  @override
  Stream<UserProfile?> get authStateChanges {
    return _authService.authStateChanges.map(_convert);
  }

  @override
  UserProfile? get currentUser => _convert(_authService.currentUser);

  @override
  Future<UserProfile> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _authService.register(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Impossible de créer le compte.');
    }

    await user.updateDisplayName(displayName);
    await user.reload();

    return UserProfile.fromFirebaseUser(
      FirebaseAuth.instance.currentUser!,
    );
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    final credential = await _authService.login(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Impossible de se connecter.');
    }

    return UserProfile.fromFirebaseUser(user);
  }

  @override
  Future<UserProfile?> signInWithGoogle() async {
    final credential = await _authService.signInWithGoogle();
    return _convert(credential?.user);
  }

  @override
  Future<void> logout() {
    return _authService.logout();
  }

  @override
  Future<void> resetPassword(String email) {
    return _authService.resetPassword(email);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Aucun utilisateur connecté.');
    }

    await user.sendEmailVerification();
  }

  @override
  Future<void> reloadUser() async {
    await FirebaseAuth.instance.currentUser?.reload();
  }
}
