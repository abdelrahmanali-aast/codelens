import '../../repositories/domain/repo.dart';

/// The document users/{uid}/portfolio/main.
class Portfolio {
  const Portfolio({
    this.githubUsername = '',
    this.bio = '',
    this.projects = const [],
  });

  static const maxProjects = 6;

  final String githubUsername;
  final String bio;

  /// Selected repositories, in the order chosen by the user.
  final List<Repo> projects;

  factory Portfolio.fromJson(Map<String, dynamic> json) => Portfolio(
    githubUsername: json['githubUsername'] as String? ?? '',
    bio: json['bio'] as String? ?? '',
    projects: [
      for (final p in json['projects'] as List? ?? [])
        Repo.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
  );

  Map<String, dynamic> toJson() => {
    'githubUsername': githubUsername,
    'bio': bio,
    'projects': [for (final p in projects) p.toJson()],
  };

  Portfolio copyWith({
    String? githubUsername,
    String? bio,
    List<Repo>? projects,
  }) => Portfolio(
    githubUsername: githubUsername ?? this.githubUsername,
    bio: bio ?? this.bio,
    projects: projects ?? this.projects,
  );

  /// Selects or removes a repository (at most [maxProjects]).
  Portfolio toggle(Repo repo) {
    if (projects.any((p) => p.id == repo.id)) {
      return copyWith(
        projects: projects.where((p) => p.id != repo.id).toList(),
      );
    }
    if (projects.length >= maxProjects) return this;
    return copyWith(projects: [...projects, repo]);
  }

  /// Indexes as given by ReorderableListView.onReorder.
  Portfolio reorder(int oldIndex, int newIndex) {
    final list = [...projects];
    if (newIndex > oldIndex) newIndex--;
    list.insert(newIndex, list.removeAt(oldIndex));
    return copyWith(projects: list);
  }

  /// Text sent by the share button.
  String shareText(String name, List<MapEntry<String, double>> languages) {
    return [
      '$name (@$githubUsername) - Developer Portfolio',
      if (bio.isNotEmpty) bio,
      '',
      'Selected projects:',
      for (final p in projects) '• ${p.name} (★ ${p.stars}) ${p.htmlUrl}',
      if (languages.isNotEmpty) ...[
        '',
        'Languages: ${languages.map((l) => '${l.key} ${l.value.round()}%').join(', ')}',
      ],
      '',
      'GitHub: https://github.com/$githubUsername',
      'Shared from CodeLens',
    ].join('\n');
  }
}
