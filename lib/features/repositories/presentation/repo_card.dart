import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/user_avatar.dart';
import '../domain/repo.dart';
import 'repo_details_screen.dart';

class RepoCard extends StatelessWidget {
  const RepoCard({super.key, required this.repo, this.footer});

  final Repo repo;

  /// Extra content under the card (used for notes on saved repositories).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Otherwise the search keyboard opens again when coming back.
          FocusManager.instance.primaryFocus?.unfocus();
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => RepoDetailsScreen(repo: repo),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    url: repo.ownerAvatar,
                    name: repo.ownerLogin,
                    radius: 11,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      repo.ownerLogin,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                repo.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (repo.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  repo.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 12),
              RepoStats(repo: repo),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

/// Language, stars and forks in one row.
class RepoStats extends StatelessWidget {
  const RepoStats({super.key, required this.repo});

  final Repo repo;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String text, [Color? color]) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        if (repo.language != null)
          item(Icons.circle, repo.language!, languageColor(repo.language!)),
        item(Icons.star_border, compactNumber(repo.stars)),
        item(Icons.call_split, compactNumber(repo.forks)),
      ],
    );
  }
}
