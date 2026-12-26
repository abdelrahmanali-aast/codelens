import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/state_views.dart';
import '../../repositories/domain/repo.dart';
import '../domain/saved_repo.dart';
import 'saved_providers.dart';

/// Adds or removes a repository from the saved list.
class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.repo});

  final Repo repo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedReposProvider).valueOrNull;
    final isSaved = saved?.any((s) => s.repo.id == repo.id) ?? false;
    return IconButton(
      tooltip: isSaved ? 'Remove bookmark' : 'Bookmark',
      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
      // Disabled until the saved list is loaded.
      onPressed: saved == null
          ? null
          : () async {
              final service = ref.read(savedServiceProvider)!;
              try {
                if (isSaved) {
                  await service.remove(repo.id);
                } else {
                  await service.save(
                    SavedRepo(repo: repo, savedAt: DateTime.now()),
                  );
                }
                if (context.mounted) {
                  showMessage(
                    context,
                    isSaved ? 'Bookmark removed.' : 'Repository saved.',
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  showMessage(context, 'Could not update the bookmark.');
                }
              }
            },
    );
  }
}
