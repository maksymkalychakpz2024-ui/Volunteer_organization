import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/profile/domain/user_profile.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance;

  static final AuthRepository instance = AuthRepository();

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  UserProfile? get currentProfile {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserProfile(
      id: user.uid,
      displayName: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      hasPassword: hasPasswordProvider,
      hasGoogle: hasGoogleProvider,
    );
  }

  static const String _passwordProviderId = 'password';
  static const String _googleProviderId = 'google.com';

  List<String> get linkedProviderIds =>
      _auth.currentUser?.providerData.map((info) => info.providerId).toList() ??
      const [];

  bool get hasPasswordProvider =>
      linkedProviderIds.contains(_passwordProviderId);

  bool get hasGoogleProvider => linkedProviderIds.contains(_googleProviderId);

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _run(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
        await credential.user?.reload();
      }
    });
  }

  Future<void> signIn({required String email, required String password}) {
    return _run(() async {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    });
  }

  Future<bool> signInWithGoogle() {
    return _run(() async {
      final provider = GoogleAuthProvider();
      final credential = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      return credential.additionalUserInfo?.isNewUser ?? false;
    });
  }

  Future<void> linkGoogle() {
    return _run(() async {
      final user = _requireUser();
      final provider = GoogleAuthProvider();
      if (kIsWeb) {
        await user.linkWithPopup(provider);
      } else {
        await user.linkWithProvider(provider);
      }
      await user.reload();
    });
  }

  Future<void> signOut() => _run(() => _auth.signOut());

  Future<void> sendPasswordResetEmail({required String email}) {
    return _run(() async {
      try {
        await _auth.sendPasswordResetEmail(email: email);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') return;
        rethrow;
      }
    });
  }

  Future<void> updateDisplayName(String displayName) {
    return _run(() async {
      final user = _requireUser();
      await user.updateDisplayName(displayName.trim());
      await user.reload();
      await _syncProfileDocument(user.uid, {'displayName': displayName.trim()});
    });
  }

  Future<void> updatePhotoUrl(String? photoUrl) {
    return _run(() async {
      final user = _requireUser();
      await user.updatePhotoURL(photoUrl);
      await user.reload();
      await _syncProfileDocument(user.uid, {'photoUrl': photoUrl});
    });
  }

  Future<void> _syncProfileDocument(
    String uid,
    Map<String, Object?> fields,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException {}
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _run(() async {
      final user = _requireUser();
      if (!hasPasswordProvider) {
        throw const AuthException(
          'no-password-provider',
          'Цей обліковий запис використовує вхід через Google, тому пароля немає',
        );
      }
      final email = user.email;
      if (email == null) {
        throw const AuthException(
          'no-email',
          'Для цього облікового запису зміна пароля недоступна',
        );
      }
      try {
        final credential = EmailAuthProvider.credential(
          email: email,
          password: currentPassword,
        );
        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPassword);
      } on FirebaseAuthException catch (e) {
        const wrongPasswordCodes = [
          'wrong-password',
          'invalid-credential',
          'invalid-login-credentials',
        ];
        if (wrongPasswordCodes.contains(e.code)) {
          throw const AuthException(
            'wrong-current-password',
            'Невірний поточний пароль',
          );
        }
        rethrow;
      }
    });
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('no-user', 'Сеанс завершено. Увійдіть знову');
    }
    return user;
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromCode(e.code);
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      throw AuthException.fromCode('unknown');
    }
  }
}
