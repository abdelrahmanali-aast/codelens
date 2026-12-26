import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_service.dart';
import '../domain/app_user.dart';

final authServiceProvider = Provider(
  (ref) => AuthService(FirebaseAuth.instance, FirebaseFirestore.instance),
);

/// The signed-in Firebase user (null when logged out).
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).userChanges,
);

/// Id of the signed-in user. Data providers watch it so they reload when a
/// different person signs in.
final uidProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).valueOrNull?.uid,
);

/// The users/{uid} document.
final userProfileProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(authServiceProvider).watchUser(uid);
});
