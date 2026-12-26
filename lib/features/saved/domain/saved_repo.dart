import '../../repositories/domain/repo.dart';

/// The document users/{uid}/saved_repositories/{repositoryId}.
class SavedRepo {
  const SavedRepo({required this.repo, this.note = '', required this.savedAt});

  final Repo repo;
  final String note;
  final DateTime savedAt;

  factory SavedRepo.fromJson(Map<String, dynamic> json) => SavedRepo(
    repo: Repo.fromJson(Map<String, dynamic>.from(json['repo'] as Map)),
    note: json['note'] as String? ?? '',
    savedAt: DateTime.fromMillisecondsSinceEpoch(json['savedAt'] as int? ?? 0),
  );

  Map<String, dynamic> toJson() => {
    'repo': repo.toJson(),
    'note': note,
    'savedAt': savedAt.millisecondsSinceEpoch,
  };
}
