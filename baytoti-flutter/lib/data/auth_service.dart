import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../ui/name_prompt.dart';

/// Thin wrapper around [FirebaseAuth] for the Baytoti login/signup flow.
///
/// The app already signs in anonymously at startup (see `main.dart`), so
/// everyone has a UID. `signUp` and `signIn` upgrade that anonymous session
/// into a real account using `linkWithCredential`, preserving the UID so
/// existing lists stay attached to the same user.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> get userChanges => _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  bool get isSignedInWithAccount {
    final u = _auth.currentUser;
    return u != null && !u.isAnonymous;
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = EmailAuthProvider.credential(email: email, password: password);
    final current = _auth.currentUser;
    UserCredential result;
    if (current != null && current.isAnonymous) {
      try {
        result = await current.linkWithCredential(cred);
      } on FirebaseAuthException catch (e) {
        // email already in use or similar — fall back to plain create so the
        // caller can show a clear message instead of silently merging.
        if (e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use') {
          rethrow;
        }
        result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } else {
      result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    }

    final trimmed = displayName.trim();
    if (trimmed.isNotEmpty) {
      await result.user?.updateDisplayName(trimmed);
      await DisplayName.set(trimmed);
    }

    try {
      await result.user?.sendEmailVerification();
    } catch (_) {
      // non-fatal — user can request verification again later
    }
    return result;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final name = result.user?.displayName;
    if (name != null && name.trim().isNotEmpty) {
      await DisplayName.set(name.trim());
    }
    return result;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> sendVerificationEmail() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  /// Signs out of the real account and returns the app to an anonymous
  /// session so the user can still browse as a guest.
  Future<void> signOut() async {
    await _auth.signOut();
    if (_auth.currentUser != null) return;
    try {
      final cred = await _auth
          .signInAnonymously()
          .timeout(const Duration(seconds: 10));
      debugPrint(
          '[AUTH] signed in anonymously uid=${cred.user?.uid} (post sign-out)');
    } on FirebaseAuthException catch (e) {
      debugPrint(
          '[AUTH] anonymous fallback failed code=${e.code} message=${e.message}');
    } on TimeoutException {
      debugPrint('[AUTH] anonymous fallback timed out after 10s');
    } catch (e) {
      debugPrint('[AUTH] anonymous fallback unexpected error: $e');
    }
  }
}

String friendlyAuthError(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'البريد الإلكتروني غير صالح';
    case 'user-disabled':
      return 'هذا الحساب موقوف';
    case 'user-not-found':
      return 'لا يوجد حساب بهذا البريد';
    case 'wrong-password':
    case 'invalid-credential':
      return 'كلمة المرور غير صحيحة';
    case 'email-already-in-use':
    case 'credential-already-in-use':
      return 'هذا البريد مسجّل مسبقاً';
    case 'weak-password':
      return 'كلمة المرور ضعيفة — استخدم ٨ خانات على الأقل';
    case 'too-many-requests':
      return 'محاولات كثيرة — حاول لاحقاً';
    case 'network-request-failed':
      return 'لا يوجد اتصال بالإنترنت';
    default:
      return e.message ?? 'حدث خطأ غير متوقع';
  }
}