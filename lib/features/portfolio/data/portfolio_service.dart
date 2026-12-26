import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/services/firestore_write.dart';
import '../domain/portfolio.dart';

class PortfolioService {
  PortfolioService(FirebaseFirestore db, String uid)
    : _user = db.collection('users').doc(uid);

  final DocumentReference<Map<String, dynamic>> _user;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _user.collection('portfolio').doc('main');

  Future<Portfolio?> load() async {
    final snapshot = await _doc.get();
    return snapshot.exists ? Portfolio.fromJson(snapshot.data()!) : null;
  }

  Future<void> save(Portfolio portfolio) async {
    await queuedWrite(_doc.set(portfolio.toJson()));
    await queuedWrite(
      _user.set({
        'githubUsername': portfolio.githubUsername,
      }, SetOptions(merge: true)),
    );
  }
}
