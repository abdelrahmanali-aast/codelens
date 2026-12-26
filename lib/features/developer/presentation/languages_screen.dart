import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/language_chart.dart';
import '../../../core/widgets/state_views.dart';
import 'developer_providers.dart';

/// Screen 9: donut chart of a developer's languages.
class LanguagesScreen extends ConsumerWidget {
  const LanguagesScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = userLanguagesProvider(username);
    return Scaffold(
      appBar: AppBar(title: Text('$username · Languages')),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        loading: const ShimmerList(count: 3, height: 140),
        data: (bytes) => bytes.isEmpty
            ? const MessageView(
                icon: Icons.pie_chart_outline,
                title: 'No languages yet',
                message: 'No code was found in the public repositories.',
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: LanguageChart(bytes: bytes, height: 260),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Percentages are based on bytes of code in up to '
                    '$chartRepoLimit most recently updated public '
                    'repositories (forks not counted).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
      ),
    );
  }
}
