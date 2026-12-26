import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/services/firestore_write.dart';
import '../domain/app_user.dart';

/// Thrown when an email/password account has not clicked the verification link.
class EmailNotVerifiedException implements Exception {}

/// All Firebase Authentication work, plus the users/{uid} document.
class AuthService {
  AuthService(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  bool _googleReady = false;

  User? get currentUser => _auth.currentUser;

  /// userChanges also fires when an account is linked (GitHub).
  Stream<User?> get userChanges => _auth.userChanges();

  /// Social accounts are trusted; password accounts must verify the email.
  static bool isAllowed(User user) =>
      user.emailVerified ||
      user.providerData.any((p) => p.providerId != 'password');

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Stream<AppUser?> watchUser(String uid) => userDoc(
    uid,
  ).snapshots().map((doc) => doc.exists ? AppUser.fromJson(doc.data()!) : null);

  Future<void> signUp(String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    try {
      await user.updateDisplayName(name);
      await queuedWrite(
        userDoc(
          user.uid,
        ).set(AppUser(uid: user.uid, name: name, email: email).toJson()),
      );
      await user.sendEmailVerification();
    } finally {
      await _auth.signOut();
    }
  }

  /// If the email is not verified the user stays signed in (so the email can
  /// be re-sent) and [EmailNotVerifiedException] is thrown.
  Future<void> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.reload();
    final user = _auth.currentUser!;
    if (!isAllowed(user)) throw EmailNotVerifiedException();
    await _ensureUserDoc(user);
  }

  Future<void> resendVerification() async =>
      _auth.currentUser?.sendEmailVerification();

  Future<void> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize();
      _googleReady = true;
    }
    final account = await google.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    await _ensureUserDoc(result.user!);
  }

  Future<void> signInWithGitHub() async {
    final result = await _auth.signInWithProvider(GithubAuthProvider());
    await _ensureUserDoc(
      result.user!,
      githubUsername: result.additionalUserInfo?.username,
    );
  }

  /// Connects GitHub to the signed-in account (Settings screen).
  Future<String?> linkGitHub() async {
    final user = _auth.currentUser!;
    final result = await user.linkWithProvider(GithubAuthProvider());
    final username = result.additionalUserInfo?.username;
    await _ensureUserDoc(user, githubUsername: username);
    return username;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    if (_googleReady) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  /// Creates users/{uid} on first social sign-in, without overwriting data.
  Future<void> _ensureUserDoc(User user, {String? githubUsername}) async {
    final ref = userDoc(user.uid);
    final exists = (await ref.get()).exists;
    final data = <String, dynamic>{
      if (!exists)
        ...AppUser(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
        ).toJson(),
      'githubUsername': ?githubUsername,
    };
    if (data.isEmpty) return;
    await queuedWrite(ref.set(data, SetOptions(merge: true)));
  }
}

/// Turns Firebase errors into messages a user understands.
String authErrorMessage(Object error) {
  if (error is GoogleSignInException) {
    return error.code == GoogleSignInExceptionCode.canceled
        ? 'Google sign-in was cancelled.'
        : 'Google sign-in failed. Check the Firebase setup (SHA-1).';
  }
  if (error is! FirebaseException) {
    return 'Something went wrong. Please try again.';
  }
  return switch (error.code) {
    'invalid-email' => 'This email address is not valid.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Wrong email or password.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'The password is too weak.',
    'too-many-requests' => 'Too many attempts. Please wait and try again.',
    'network-request-failed' || 'unavailable' => 'No internet connection.',
    'account-exists-with-different-credential' =>
      'This email is registered with another sign-in method. Sign in that '
          'way, then link GitHub from your profile.',
    'credential-already-in-use' =>
      'This GitHub account is linked to another user.',
    'provider-already-linked' => 'GitHub is already linked.',
    'web-context-canceled' || 'canceled' => 'Sign-in was cancelled.',
    'operation-not-allowed' =>
      'This sign-in method is not enabled in the Firebase console.',
    _ => error.message ?? 'Request failed (${error.code}).',
  };
}
