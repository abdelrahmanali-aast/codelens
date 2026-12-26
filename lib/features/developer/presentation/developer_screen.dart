import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../repositories/presentation/repo_list_view.dart';
import '../domain/developer.dart';
import 'developer_providers.dart';
import 'languages_screen.dart';

/// Screen 8: find a developer by username and see their profile.
class DeveloperScreen extends ConsumerStatefulWidget {
  const DeveloperScreen({super.key, this.username = ''});

  final String username;

  @override
  ConsumerState<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends ConsumerState<DeveloperScreen> {
  late final _controller = TextEditingController(text: widget.username);
  late String _username = widget.username;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _find() {
    final name = _controller.text.trim().replaceAll('@', '');
    if (!isValidGitHubUsername(name)) {
      showMessage(context, 'Enter a valid GitHub username.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _username = name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Developer')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _find(),
              decoration: InputDecoration(
                hintText: 'GitHub username',
                prefixIcon: const Icon(Icons.alternate_email),
                suffixIcon: IconButton(
                  tooltip: 'Find developer',
                  icon: const Icon(Icons.search),
                  onPressed: _find,
                ),
              ),
            ),
          ),
          Expanded(child: _profile()),
        ],
      ),
    );
  }

  Widget _profile() {
    if (_username.isEmpty) {
      return const MessageView(
        icon: Icons.person_search_outlined,
        title: 'Find a developer',
        message: 'Type a GitHub username, for example "flutter".',
      );
    }
    return AsyncView(
      value: ref.watch(developerProvider(_username)),
      onRetry: () => ref.invalidate(developerProvider(_username)),
      data: (developer) => RepoListView(
        key: ValueKey(developer.login),
        query: (q: '', sort: '', user: developer.login),
        header: _Header(developer: developer),
        emptyMessage: 'This developer has no public repositories.',
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.developer});

  final Developer developer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget count(String label, int value) => Column(
      children: [
        Text(compactNumber(value), style: theme.textTheme.titleMedium),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          UserAvatar(
            url: developer.avatarUrl,
            name: developer.login,
            radius: 44,
          ),
          const SizedBox(height: 12),
          if (developer.name.isNotEmpty)
            Text(developer.name, style: theme.textTheme.titleLarge),
          Text(
            '@${developer.login}',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (developer.bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(developer.bio, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              count('Followers', developer.followers),
              count('Following', developer.following),
              count('Public repos', developer.publicRepos),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.pie_chart_outline),
              label: const Text('Language statistics'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => LanguagesScreen(username: developer.login),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
