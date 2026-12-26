import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/saved_service.dart';
import '../domain/saved_repo.dart';

final savedServiceProvider = Provider<SavedService?>((ref) {
  final uid = ref.watch(uidProvider);
  return uid == null ? null : SavedService(FirebaseFirestore.instance, uid);
});

final savedReposProvider = StreamProvider<List<SavedRepo>>(
  (ref) => ref.watch(savedServiceProvider)?.watch() ?? Stream.value(const []),
);
