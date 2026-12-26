/// The Firestore document users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.githubUsername = '',
  });

  final String uid;
  final String name;
  final String email;
  final String githubUsername;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    uid: json['uid'] as String? ?? '',
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    githubUsername: json['githubUsername'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'email': email,
    'githubUsername': githubUsername,
  };
}
