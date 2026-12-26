/// A GitHub repository. The JSON keys match the GitHub API, and the same map
/// is stored in Firestore for bookmarks and portfolio projects.
class Repo {
  const Repo({
    required this.id,
    required this.name,
    required this.fullName,
    required this.ownerLogin,
    required this.ownerAvatar,
    required this.description,
    required this.language,
    required this.stars,
    required this.forks,
    required this.openIssues,
    required this.defaultBranch,
    required this.htmlUrl,
    required this.isFork,
  });

  final int id;
  final String name;
  final String fullName;
  final String ownerLogin;
  final String ownerAvatar;
  final String description;
  final String? language;
  final int stars;
  final int forks;
  final int openIssues;
  final String defaultBranch;
  final String htmlUrl;
  final bool isFork;

  factory Repo.fromJson(Map<String, dynamic> json) {
    final owner = Map<String, dynamic>.from(json['owner'] as Map? ?? {});
    return Repo(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      ownerLogin: owner['login'] as String? ?? '',
      ownerAvatar: owner['avatar_url'] as String? ?? '',
      description: json['description'] as String? ?? '',
      language: json['language'] as String?,
      stars: json['stargazers_count'] as int? ?? 0,
      forks: json['forks_count'] as int? ?? 0,
      openIssues: json['open_issues_count'] as int? ?? 0,
      defaultBranch: json['default_branch'] as String? ?? 'main',
      htmlUrl: json['html_url'] as String? ?? '',
      isFork: json['fork'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'full_name': fullName,
    'owner': {'login': ownerLogin, 'avatar_url': ownerAvatar},
    'description': description,
    'language': language,
    'stargazers_count': stars,
    'forks_count': forks,
    'open_issues_count': openIssues,
    'default_branch': defaultBranch,
    'html_url': htmlUrl,
    'fork': isFork,
  };
}
