import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/portfolio.dart';
import 'portfolio_preview_screen.dart';
import 'portfolio_providers.dart';

/// Screen 11: link a GitHub username, pick and order projects, edit the bio.
class PortfolioBuilderScreen extends ConsumerWidget {
  const PortfolioBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(portfolioProvider);
    final uid = ref.watch(uidProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio Builder')),
      // isLoading is checked first so that the previous user's portfolio is
      // never shown while the new one loads.
      body: state.isLoading
          ? const ShimmerList()
          : AsyncView(
              value: state,
              onRetry: () => ref.invalidate(portfolioProvider),
              // A new key per user resets the text fields.
              data: (portfolio) =>
                  _Editor(key: ValueKey(uid), portfolio: portfolio),
            ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({super.key, required this.portfolio});

  final Portfolio portfolio;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final _username = TextEditingController(
    text: widget.portfolio.githubUsername,
  );
  late final _bio = TextEditingController(text: widget.portfolio.bio);
  bool _saving = false;

  @override
  void dispose() {
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _loadRepos() {
    final name = _username.text.trim().replaceAll('@', '');
    if (!isValidGitHubUsername(name)) {
      showMessage(context, 'Enter a valid GitHub username.');
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(portfolioProvider.notifier).setUsername(name);
    ref.invalidate(pickableReposProvider(name));
  }

  Future<bool> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(portfolioProvider.notifier).save(_bio.text.trim());
      if (mounted) showMessage(context, 'Portfolio saved.');
      return true;
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save the portfolio.');
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _preview() async {
    FocusScope.of(context).unfocus();
    if (!await _save() || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const PortfolioPreviewScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final portfolio = widget.portfolio;
    final notifier = ref.read(portfolioProvider.notifier);
    final username = portfolio.githubUsername;
    final canSave = username.isNotEmpty && !_saving;

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: theme.textTheme.titleMedium),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _username,
                autocorrect: false,
                onSubmitted: (_) => _loadRepos(),
                decoration: const InputDecoration(
                  labelText: 'GitHub username',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _loadRepos, child: const Text('Load')),
          ],
        ),
        title('Portfolio biography'),
        TextField(
          controller: _bio,
          maxLength: 250,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Tell people what you build',
          ),
        ),
        if (portfolio.projects.isNotEmpty) ...[
          title('Selected projects (drag to reorder)'),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorder: notifier.reorder,
            children: [
              for (final (i, repo) in portfolio.projects.indexed)
                Card(
                  key: ValueKey(repo.id),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Text(
                      '${i + 1}',
                      style: theme.textTheme.titleMedium,
                    ),
                    title: Text(repo.name),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.close),
                          onPressed: () => notifier.toggle(repo),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: canSave ? _save : null,
                child: const Text('Save'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: canSave ? _preview : null,
                child: const Text('Preview'),
              ),
            ),
          ],
        ),
        title(
          'Your repositories '
          '(${portfolio.projects.length}/${Portfolio.maxProjects} selected)',
        ),
        if (username.isEmpty)
          const Text('Enter your GitHub username and tap Load.')
        else
          _repoPicker(username),
      ],
    );
  }

  Widget _repoPicker(String username) {
    final portfolio = widget.portfolio;
    final full = portfolio.projects.length >= Portfolio.maxProjects;
    return AsyncView(
      value: ref.watch(pickableReposProvider(username)),
      onRetry: () => ref.invalidate(pickableReposProvider(username)),
      loading: const ShimmerList(count: 4, height: 56),
      data: (repos) => repos.isEmpty
          ? const Text('This account has no public repositories.')
          : Column(
              children: [
                for (final repo in repos)
                  Builder(
                    builder: (context) {
                      final selected = portfolio.projects.any(
                        (p) => p.id == repo.id,
                      );
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selected,
                        title: Text(repo.name),
                        subtitle: Text(
                          '★ ${compactNumber(repo.stars)}'
                          '${repo.language == null ? '' : ' · ${repo.language}'}'
                          '${repo.isFork ? ' · fork' : ''}',
                        ),
                        onChanged: full && !selected
                            ? null
                            : (_) => ref
                                  .read(portfolioProvider.notifier)
                                  .toggle(repo),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}
