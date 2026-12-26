import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../repositories/domain/repo.dart';
import '../../repositories/presentation/repo_providers.dart';
import '../data/portfolio_service.dart';
import '../domain/portfolio.dart';

final portfolioServiceProvider = Provider<PortfolioService?>((ref) {
  final uid = ref.watch(uidProvider);
  return uid == null ? null : PortfolioService(FirebaseFirestore.instance, uid);
});

/// The portfolio being edited. Loaded from Firestore once per user.
class PortfolioEditor extends AsyncNotifier<Portfolio> {
  @override
  Future<Portfolio> build() async {
    final service = ref.watch(portfolioServiceProvider);
    if (service == null) return const Portfolio();
    final saved = await service.load();
    if (saved != null) return saved;
    // New portfolio: start with the linked GitHub username, if there is one.
    final user = await ref
        .read(authServiceProvider)
        .watchUser(ref.read(uidProvider)!)
        .first;
    return Portfolio(githubUsername: user?.githubUsername ?? '');
  }

  Portfolio get _current => state.requireValue;

  /// Changing the account clears projects of the previous one.
  void setUsername(String username) {
    if (username.toLowerCase() == _current.githubUsername.toLowerCase()) {
      return;
    }
    state = AsyncData(
      _current.copyWith(githubUsername: username, projects: []),
    );
  }

  void toggle(Repo repo) => state = AsyncData(_current.toggle(repo));

  void reorder(int from, int to) =>
      state = AsyncData(_current.reorder(from, to));

  Future<void> save(String bio) async {
    final portfolio = _current.copyWith(bio: bio);
    state = AsyncData(portfolio);
    await ref.read(portfolioServiceProvider)!.save(portfolio);
  }
}

final portfolioProvider = AsyncNotifierProvider<PortfolioEditor, Portfolio>(
  PortfolioEditor.new,
);

/// Public repositories the user can pick from (up to 100).
final pickableReposProvider = FutureProvider.autoDispose
    .family<List<Repo>, String>(
      (ref, username) =>
          ref.watch(githubRepositoryProvider).userRepos(username, perPage: 100),
    );
