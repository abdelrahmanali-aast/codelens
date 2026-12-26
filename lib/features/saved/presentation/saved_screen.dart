import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/state_views.dart';
import '../../repositories/presentation/repo_card.dart';
import '../domain/saved_repo.dart';
import 'saved_providers.dart';

/// Screen 10: bookmarks with personal notes.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedReposProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: AsyncView(
        // While switching users, do not show the previous user's list.
        value: saved.isLoading ? const AsyncLoading<List<SavedRepo>>() : saved,
        onRetry: () => ref.invalidate(savedReposProvider),
        data: (items) => items.isEmpty
            ? const MessageView(
                icon: Icons.bookmark_border,
                title: 'No saved repositories',
                message: 'Open a repository and tap the bookmark icon.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => RepoCard(
                  key: ValueKey(items[i].repo.id),
                  repo: items[i].repo,
                  footer: _NoteRow(saved: items[i]),
                ),
              ),
      ),
    );
  }
}

class _NoteRow extends ConsumerWidget {
  const _NoteRow({required this.saved});

  final SavedRepo saved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 24),
        Text(
          saved.note.isEmpty ? 'No note yet' : saved.note,
          style: saved.note.isEmpty
              ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
              : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.edit_note),
              label: Text(saved.note.isEmpty ? 'Add note' : 'Edit note'),
              onPressed: () => _editNote(context, ref),
            ),
            IconButton(
              tooltip: 'Remove bookmark',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _remove(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _editNote(BuildContext context, WidgetRef ref) async {
    final service = ref.read(savedServiceProvider)!;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: saved.note),
    );
    if (note == null) return;
    try {
      await service.updateNote(saved.repo.id, note.trim());
    } catch (_) {
      if (context.mounted) showMessage(context, 'Could not save the note.');
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final service = ref.read(savedServiceProvider)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await service.remove(saved.repo.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Removed ${saved.repo.name}.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => service.save(saved),
            ),
          ),
        );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not remove the bookmark.')),
      );
    }
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Personal note'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 500,
        minLines: 3,
        maxLines: 6,
        decoration: const InputDecoration(hintText: 'Why did you save this?'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save note'),
        ),
      ],
    );
  }
}
