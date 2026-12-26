import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/firestore_write.dart';
import '../domain/saved_repo.dart';

/// Bookmarks of one user in Cloud Firestore.
class SavedService {
  SavedService(FirebaseFirestore db, String uid)
    : _collection = db
          .collection('users')
          .doc(uid)
          .collection('saved_repositories');

  final CollectionReference<Map<String, dynamic>> _collection;

  /// Real-time list, newest first.
  Stream<List<SavedRepo>> watch() => _collection
      .orderBy('savedAt', descending: true)
      .snapshots()
      .map((s) => [for (final d in s.docs) SavedRepo.fromJson(d.data())]);

  Future<void> save(SavedRepo saved) =>
      queuedWrite(_collection.doc('${saved.repo.id}').set(saved.toJson()));

  Future<void> updateNote(int repoId, String note) =>
      queuedWrite(_collection.doc('$repoId').update({'note': note}));

  Future<void> remove(int repoId) =>
      queuedWrite(_collection.doc('$repoId').delete());
}
