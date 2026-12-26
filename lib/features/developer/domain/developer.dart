/// A GitHub user profile (GET /users/{username}).
class Developer {
  const Developer({
    required this.login,
    required this.name,
    required this.avatarUrl,
    required this.bio,
    required this.followers,
    required this.following,
    required this.publicRepos,
  });

  final String login;
  final String name;
  final String avatarUrl;
  final String bio;
  final int followers;
  final int following;
  final int publicRepos;

  factory Developer.fromJson(Map<String, dynamic> json) => Developer(
    login: json['login'] as String,
    name: json['name'] as String? ?? '',
    avatarUrl: json['avatar_url'] as String? ?? '',
    bio: json['bio'] as String? ?? '',
    followers: json['followers'] as int? ?? 0,
    following: json['following'] as int? ?? 0,
    publicRepos: json['public_repos'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'login': login,
    'name': name,
    'avatar_url': avatarUrl,
    'bio': bio,
    'followers': followers,
    'following': following,
    'public_repos': publicRepos,
  };
}
