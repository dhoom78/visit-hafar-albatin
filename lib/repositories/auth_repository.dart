// Flutter authentication: sign in, sign up, and profile updates.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_language.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  late final Stream<User?> _authStateChangesStream = _auth
      .authStateChanges()
      .asBroadcastStream();
  final Map<String, Stream<Map<String, dynamic>>> _profileStreams =
      <String, Stream<Map<String, dynamic>>>{};

  Stream<User?> authStateChanges() => _authStateChangesStream;

  Stream<Map<String, dynamic>> watchUserProfile(String uid) {
    return _profileStreams.putIfAbsent(
      uid,
      () => _firestore
          .collection('users')
          .doc(uid)
          .snapshots()
          .map((snapshot) => snapshot.data() ?? <String, dynamic>{})
          .asBroadcastStream(),
    );
  }

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({
    required String email,
    required String password,
    required AppLanguage language,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      await _syncUserProfile(user, preferredLanguage: language);
    }
  }

  Future<void> signUp({
    required String displayName,
    required String email,
    required String password,
    required AppLanguage language,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) return;

    await user.updateDisplayName(displayName.trim());
    await _syncUserProfile(
      user,
      preferredLanguage: language,
      displayName: displayName.trim(),
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile({
    required String displayName,
    required String email,
    required String phone,
    required AppLanguage language,
    String currentPassword = '',
    String newPassword = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }

    final trimmedDisplayName = displayName.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final trimmedCurrentPassword = currentPassword.trim();
    final trimmedNewPassword = newPassword.trim();
    final currentEmail = user.email?.trim() ?? '';
    final currentDisplayName = user.displayName?.trim() ?? '';
    final isEmailChanged = trimmedEmail != currentEmail;
    final isPasswordChanged = trimmedNewPassword.isNotEmpty;
    final isDisplayNameChanged = trimmedDisplayName != currentDisplayName;

    if ((isEmailChanged || isPasswordChanged) &&
        trimmedCurrentPassword.isEmpty) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }

    if (isEmailChanged || isPasswordChanged) {
      if (currentEmail.isEmpty) {
        throw FirebaseAuthException(code: 'requires-recent-login');
      }

      final credential = EmailAuthProvider.credential(
        email: currentEmail,
        password: trimmedCurrentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    }

    if (isDisplayNameChanged) {
      await user.updateDisplayName(trimmedDisplayName);
    }

    if (isEmailChanged) {
      await user.verifyBeforeUpdateEmail(trimmedEmail);
    }

    if (isPasswordChanged) {
      await user.updatePassword(trimmedNewPassword);
    }

    await user.reload();
    final refreshedUser = _auth.currentUser ?? user;

    await _syncUserProfile(
      refreshedUser,
      preferredLanguage: language,
      displayName: trimmedDisplayName,
      email: refreshedUser.email,
      phone: trimmedPhone,
    );
  }

  Future<void> _syncUserProfile(
    User user, {
    required AppLanguage preferredLanguage,
    String? displayName,
    String? email,
    String? phone,
  }) {
    final data = <String, dynamic>{
      'uid': user.uid,
      'email': email ?? user.email,
      'displayName': displayName ?? user.displayName,
      'preferredLanguage': preferredLanguage.code,
      'role': 'user',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (phone != null) {
      data['phone'] = phone.trim().isEmpty ? null : phone.trim();
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .set(data, SetOptions(merge: true));
  }
}
