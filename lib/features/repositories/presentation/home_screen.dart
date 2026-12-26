import 'package:flutter/material.dart';

import '../../../core/widgets/app_logo.dart';
import '../../developer/presentation/developer_screen.dart';
import 'repo_list_view.dart';
import 'repo_providers.dart';

/// Screen 5: most starred repositories created during the last seven days.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static RepoQuery weeklyQuery([DateTime? now]) {
    final since = (now ?? DateTime.now()).subtract(const Duration(days: 7));
    final date = since.toIso8601String().substring(0, 10);
    return (q: 'created:>$date', sort: 'stars', user: '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [AppLogo(size: 28), SizedBox(width: 8), Text('CodeLens')],
        ),
        actions: [
          IconButton(
            tooltip: 'Find a developer',
            icon: const Icon(Icons.person_search_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const DeveloperScreen()),
            ),
          ),
        ],
      ),
      body: RepoListView(
        query: weeklyQuery(),
        header: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Text(
            'Popular this week',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }
}
