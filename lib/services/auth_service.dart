
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Utilisateur actuellement connecté
  User? get currentUser => _auth.currentUser;

  // Écouter les changements de connexion
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Inscription avec email et mot de passe
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Connexion avec email et mot de passe
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Connexion avec Google
  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      // Connexion Google pour Chrome et Web
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();

      googleProvider.addScope('email');

      return await _auth.signInWithPopup(googleProvider);
    } else {
      // Connexion Google pour Android
      final GoogleSignInAccount? googleUser =
          await GoogleSignIn().signIn();

      // L'utilisateur a annulé la connexion
      if (googleUser == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    }
  }

  // Déconnexion
  Future<void> logout() async {
    if (!kIsWeb) {
      await GoogleSignIn().signOut();
    }

    await _auth.signOut();
  }

  // Réinitialisation du mot de passe
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}
