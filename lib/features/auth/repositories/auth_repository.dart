import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:travel_journal/core/utils/app_exception.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _isGoogleSignInInitialized = false;

  Future<void> _ensureInitialized() async {
    if (!_isGoogleSignInInitialized) {
      try {
        await _googleSignIn.initialize();
        _isGoogleSignInInitialized = true;
      } catch (e) {
        // print('Failed to initialize Google Sign-In: $e');
        rethrow;
      }
    }
  }

  Never _handleFirebaseError(FirebaseAuthException e) {
    debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
    
    String message = 'Сталася невідома помилка';

    switch (e.code) {
      case 'user-not-found':
        message = 'Користувача з таким email не знайдено.';
        break;
      case 'wrong-password':
        message = 'Невірний пароль.';
        break;
      case 'email-already-in-use':
        message = 'Цей email вже використовується іншим акаунтом.';
        break;
      case 'invalid-email':
        message = 'Некоректний формат email.';
        break;
      case 'weak-password':
        message = 'Пароль занадто простий (мінімум 6 символів).';
        break;
      case 'network-request-failed':
        message = 'Помилка мережі. Перевірте інтернет.';
        break;
      case 'too-many-requests':
        message = 'Забагато спроб. Спробуйте пізніше.';
        break;
      case 'credential-already-in-use':
        message = 'Ці дані вже пов’язані з іншим користувачем.';
        break;
      case 'user-disabled':
        message = 'Цей акаунт заблоковано.';
        break;
    }
    
    throw AppException(message, code: e.code);
  }

  // Email/Password Sign In
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      _handleFirebaseError(e);
    } catch (e) {
      throw AppException('Помилка входу: $e');
    }
  }

  // Email/Password Sign Up
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await userCredential.user?.updateDisplayName(name);
    } on FirebaseAuthException catch (e) {
      _handleFirebaseError(e);
    } catch (e) {
      throw AppException('Помилка реєстрації: $e');
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      throw AppException("помилка виходу: $e");
    }
  }

  // Google Sign In
  Future<UserCredential> signInWithGoogle() async {
    await _ensureInitialized();
    
    try {
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      _handleFirebaseError(e);
    } catch (e) {
      debugPrint('Google Sign In Error: $e');
      throw AppException('Не вдалося увійти через Google. Перевірте з\'єднання.');
    }
  }
}
