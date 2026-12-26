import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/widgets/state_views.dart';
import 'repo_list_view.dart';

const searchLanguages = [
  'Any', 'Dart', 'JavaScript', 'TypeScript', 'Python', 'Java', 'Kotlin',
  'Swift', 'C', 'C++', 'C#', 'Go', 'Rust', 'PHP', 'Ruby', 'HTML', 'CSS', //
];

/// Label shown to the user -> GitHub `sort` parameter.
const sortOptions = {
  'Best match': '',
  'Most stars': 'stars',
  'Most forks': 'forks',
  'Recently updated': 'updated',
};

/// Builds the GitHub search text, e.g. `chat language:"C++"`.
String buildSearchQuery(String keyword, String language) {
  return [
    keyword.trim(),
    if (language != 'Any') 'language:"$language"',
  ].where((part) => part.isNotEmpty).join(' ');
}

/// Screen 6: keyword search with language filter, sorting and debounce.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _keyword = '';
  String _language = 'Any';
  String _sort = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Waits until the user stops typing, so we do not call the API per letter.
  void _onTyping(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), () => _search(text));
  }

  void _search(String text) {
    _debounce?.cancel();
    if (text.trim() == _keyword) return;
    setState(() => _keyword = text.trim());
    _logLanguage();
  }

  void _logLanguage() {
    if (_language != 'Any') {
      ref.read(analyticsProvider).logLanguageSearch(_language);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = buildSearchQuery(_keyword, _language);
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onChanged: _onTyping,
                  onSubmitted: _search,
                  decoration: InputDecoration(
                    hintText: 'Search repositories',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        _search('');
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _dropdown(
                        label: 'Language',
                        value: _language,
                        items: {for (final l in searchLanguages) l: l},
                        onChanged: (v) {
                          setState(() => _language = v);
                          _logLanguage();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _dropdown(
                        label: 'Sort by',
                        value: _sort,
                        items: {
                          for (final e in sortOptions.entries) e.value: e.key,
                        },
                        onChanged: (v) => setState(() => _sort = v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? const MessageView(
                    icon: Icons.manage_search,
                    title: 'Search GitHub',
                    message: 'Type a keyword or choose a language.',
                  )
                : RepoListView(
                    query: (q: q, sort: _sort, user: ''),
                    emptyMessage: 'Try another keyword or language.',
                  ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      dropdownColor: Theme.of(context).colorScheme.surfaceContainer,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        for (final item in items.entries)
          DropdownMenuItem(value: item.key, child: Text(item.value)),
      ],
      onChanged: (v) => onChanged(v!),
    );
  }
}
