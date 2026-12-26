import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/language_chart.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../developer/presentation/developer_providers.dart';
import '../../repositories/presentation/repo_card.dart';
import '../../repositories/presentation/repo_providers.dart';
import '../domain/portfolio.dart';
import 'portfolio_providers.dart';

/// Screen 12: the portfolio card and the share button.
class PortfolioPreviewScreen extends ConsumerWidget {
  const PortfolioPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolio =
        ref.watch(portfolioProvider).valueOrNull ?? const Portfolio();
    final username = portfolio.githubUsername;
    final developer = ref.watch(developerProvider(username));
    final fullNames = portfolio.projects.map((p) => p.fullName).join(',');
    final languages = ref.watch(languagesProvider(fullNames));
    final accountName = ref.watch(userProfileProvider).valueOrNull?.name ?? '';
    final theme = Theme.of(context);

    final githubName = developer.valueOrNull?.name ?? '';
    final name = githubName.isNotEmpty
        ? githubName
        : (accountName.isNotEmpty ? accountName : username);

    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio Preview')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.share),
        label: const Text('Share'),
        onPressed: () => SharePlus.instance.share(
          ShareParams(
            text: portfolio.shareText(
              name,
              languagePercentages(languages.valueOrNull ?? {}),
            ),
            subject: '$name - Developer Portfolio',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AsyncView(
                value: developer,
                onRetry: () => ref.invalidate(developerProvider(username)),
                loading: const LinearProgressIndicator(),
                data: (dev) => Column(
                  children: [
                    UserAvatar(url: dev.avatarUrl, name: name, radius: 40),
                    const SizedBox(height: 12),
                    Text(name, style: theme.textTheme.titleLarge),
                    Text(
                      '@${dev.login}',
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                    if (portfolio.bio.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(portfolio.bio, textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      '${compactNumber(dev.followers)} followers · '
                      '${dev.publicRepos} public repositories',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Selected projects', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (portfolio.projects.isEmpty)
            const Text('No projects selected yet.'),
          for (final repo in portfolio.projects)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RepoCard(repo: repo),
            ),
          if (portfolio.projects.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Languages in these projects',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AsyncView(
                  value: languages,
                  onRetry: () => ref.invalidate(languagesProvider(fullNames)),
                  loading: const LinearProgressIndicator(),
                  data: (bytes) => bytes.isEmpty
                      ? const Text('No language information.')
                      : LanguageChart(bytes: bytes, height: 180),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
