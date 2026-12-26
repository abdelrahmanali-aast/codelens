import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/presentation/repo_providers.dart';
import '../domain/developer.dart';

final developerProvider = FutureProvider.autoDispose.family<Developer, String>(
  (ref, username) => ref.watch(githubRepositoryProvider).user(username),
);

/// Screen 9 data. Each repository costs one API request, so only the most
/// recently pushed original (not forked) repositories are counted.
const chartRepoLimit = 15;

final userLanguagesProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>((ref, username) async {
      final github = ref.watch(githubRepositoryProvider);
      final repos = await github.userRepos(
        username,
        perPage: 100,
        sort: 'pushed',
      );
      final own = repos.where((r) => !r.isFork).take(chartRepoLimit);
      return github.totalLanguages(own.map((r) => r.fullName));
    });
