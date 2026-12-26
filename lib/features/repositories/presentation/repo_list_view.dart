import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/state_views.dart';
import 'repo_card.dart';
import 'repo_providers.dart';

/// Scrollable repository list with shimmer, empty, error, pull-to-refresh and
/// infinite scrolling. Used by Home, Search and Developer Profile.
class RepoListView extends ConsumerWidget {
  const RepoListView({
    super.key,
    required this.query,
    this.header,
    this.emptyMessage = 'No repositories found.',
  });

  final RepoQuery query;
  final Widget? header;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(repoListProvider(query));
    final notifier = ref.read(repoListProvider(query).notifier);
    final page = list.valueOrNull;

    final Widget body;
    if (page == null) {
      body = list.isLoading
          ? const ShimmerList()
          : ErrorView(
              error: list.error!,
              onRetry: () => ref.invalidate(repoListProvider(query)),
            );
    } else if (page.items.isEmpty) {
      body = MessageView(
        icon: Icons.inbox_outlined,
        title: 'Nothing here',
        message: emptyMessage,
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (final repo in page.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RepoCard(repo: repo),
              ),
            if (page.loadingMore)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            if (page.moreError != null)
              TextButton.icon(
                onPressed: notifier.loadMore,
                icon: const Icon(Icons.refresh),
                label: Text('${page.moreError}  Retry'),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(githubApiProvider).refresh();
        ref.invalidate(repoListProvider(query));
        await ref
            .read(repoListProvider(query).future)
            .then((_) {}, onError: (_) {});
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (scroll) {
          final nearEnd =
              scroll.metrics.axis == Axis.vertical &&
              scroll.metrics.extentAfter < 400;
          if (nearEnd && page?.moreError == null) notifier.loadMore();
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [?header, body],
        ),
      ),
    );
  }
}
