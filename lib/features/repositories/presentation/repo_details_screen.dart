import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../../../core/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/language_chart.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../developer/presentation/developer_screen.dart';
import '../../saved/presentation/bookmark_button.dart';
import '../domain/repo.dart';
import 'repo_providers.dart';

/// Screen 7: repository information, languages and README.
class RepoDetailsScreen extends ConsumerWidget {
  const RepoDetailsScreen({super.key, required this.repo});

  /// Data from the list; refreshed from GET /repos/{owner}/{repo}.
  final Repo repo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullName = repo.fullName;
    final details = ref.watch(repoDetailsProvider(fullName));
    final current = details.valueOrNull ?? repo;
    final languages = ref.watch(languagesProvider(fullName));
    final readme = ref.watch(readmeProvider(fullName));
    final theme = Theme.of(context);

    Widget stat(IconData icon, String label, int value) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, size: 20),
              const SizedBox(height: 4),
              Text(compactNumber(value), style: theme.textTheme.titleMedium),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(current.name, overflow: TextOverflow.ellipsis),
        actions: [BookmarkButton(repo: current)],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(githubApiProvider).refresh();
          ref.invalidate(repoDetailsProvider(fullName));
          ref.invalidate(languagesProvider(fullName));
          ref.invalidate(readmeProvider(fullName));
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: UserAvatar(
                  url: current.ownerAvatar,
                  name: current.ownerLogin,
                ),
                title: Text(current.ownerLogin),
                subtitle: const Text('View developer profile'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        DeveloperScreen(username: current.ownerLogin),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(current.fullName, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              current.description.isEmpty
                  ? 'No description.'
                  : current.description,
            ),
            const SizedBox(height: 16),
            if (details.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${details.error}',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            Row(
              children: [
                stat(Icons.star_border, 'Stars', current.stars),
                const SizedBox(width: 8),
                stat(Icons.call_split, 'Forks', current.forks),
                const SizedBox(width: 8),
                stat(Icons.adjust, 'Open issues', current.openIssues),
              ],
            ),
            const SizedBox(height: 24),
            Text('Languages', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            AsyncView(
              value: languages,
              onRetry: () => ref.invalidate(languagesProvider(fullName)),
              loading: const LinearProgressIndicator(),
              data: (bytes) => bytes.isEmpty
                  ? const Text('No language information.')
                  : LanguageLegend(bytes: bytes),
            ),
            const SizedBox(height: 24),
            Text('README', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            AsyncView(
              value: readme,
              onRetry: () => ref.invalidate(readmeProvider(fullName)),
              loading: const ShimmerList(count: 4, height: 40),
              data: (html) => html == null
                  ? const Text('This repository has no README.')
                  : Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        // Very long READMEs are cut to keep the screen fast.
                        child: HtmlWidget(
                          html.length > 60000
                              ? '${html.substring(0, 60000)}'
                                    '<p><i>Preview shortened.</i></p>'
                              : html,
                          baseUrl: Uri.parse(
                            'https://raw.githubusercontent.com/'
                            '$fullName/${current.defaultBranch}/',
                          ),
                          // Hide GitHub's small link icons next to headings.
                          customStylesBuilder: (element) =>
                              element.classes.contains('anchor')
                              ? {'display': 'none'}
                              : null,
                          onErrorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
