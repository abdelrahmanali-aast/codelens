import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/github_repository.dart';
import '../domain/repo.dart';

final githubRepositoryProvider = Provider(
  (ref) => GitHubRepository(ref.watch(githubApiProvider)),
);

/// What a paginated repository list shows: either a search (q + sort)
/// or the repositories of one user.
typedef RepoQuery = ({String q, String sort, String user});

class RepoPage {
  const RepoPage(
    this.items, {
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.moreError,
  });

  final List<Repo> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Object? moreError;

  RepoPage copyWith({bool? loadingMore, Object? moreError}) => RepoPage(
    items,
    page: page,
    hasMore: hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: moreError,
  );
}

/// Loads repositories page by page (infinite scroll).
class RepoListNotifier
    extends AutoDisposeFamilyAsyncNotifier<RepoPage, RepoQuery> {
  @override
  Future<RepoPage> build(RepoQuery arg) => _load(1, const []);

  Future<RepoPage> _load(int page, List<Repo> previous) async {
    final github = ref.read(githubRepositoryProvider);
    final List<Repo> repos;
    final bool hasMore;
    if (arg.user.isNotEmpty) {
      repos = await github.userRepos(arg.user, page: page);
      hasMore = repos.length == GitHubRepository.pageSize;
    } else {
      (repos, hasMore) = await github.search(arg.q, sort: arg.sort, page: page);
    }
    // Results can shift between pages, so skip repositories already shown.
    final seen = previous.map((r) => r.id).toSet();
    return RepoPage(
      [...previous, ...repos.where((r) => !seen.contains(r.id))],
      page: page,
      hasMore: hasMore,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      state = AsyncData(await _load(current.page + 1, current.items));
    } catch (error) {
      state = AsyncData(current.copyWith(loadingMore: false, moreError: error));
    }
  }
}

final repoListProvider = AsyncNotifierProvider.autoDispose
    .family<RepoListNotifier, RepoPage, RepoQuery>(RepoListNotifier.new);

final repoDetailsProvider = FutureProvider.autoDispose.family<Repo, String>(
  (ref, fullName) => ref.watch(githubRepositoryProvider).repo(fullName),
);

final readmeProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, fullName) => ref.watch(githubRepositoryProvider).readmeHtml(fullName),
);

/// Language bytes of one or more repositories ("owner/a,owner/b").
final languagesProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>(
      (ref, fullNames) => ref
          .watch(githubRepositoryProvider)
          .totalLanguages(fullNames.split(',').where((n) => n.isNotEmpty)),
    );
