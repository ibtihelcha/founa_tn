
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/auth_repository_impl.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel({AuthRepository? repository})
      : _repository = repository ?? AuthRepositoryImpl();

  bool isLoading = false;
  String? errorMessage;

  UserProfile? get currentUser => _repository.currentUser;

  Stream<UserProfile?> get authStateChanges =>
      _repository.authStateChanges;

  Future<T> _execute<T>(Future<T> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      return await action();
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<UserProfile> register({
    required String email,
    required String password,
    required String displayName,
  }) {
    return _execute(() async {
      return await _repository.register(
        email: email,
        password: password,
        displayName: displayName,
      );
    });
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) {
    return _execute(() async {
      return await _repository.login(
        email: email,
        password: password,
      );
    });
  }

  Future<UserProfile?> signInWithGoogle() {
    return _execute(() async {
      return await _repository.signInWithGoogle();
    });
  }

  Future<void> logout() {
    return _execute(() async {
      await _repository.logout();
    });
  }

  Future<void> resetPassword(String email) {
    return _execute(() async {
      await _repository.resetPassword(email);
    });
  }

  Future<void> sendEmailVerification() {
    return _execute(() async {
      await _repository.sendEmailVerification();
    });
  }

  Future<void> reloadUser() {
    return _execute(() async {
      await _repository.reloadUser();
    });
  }
}
