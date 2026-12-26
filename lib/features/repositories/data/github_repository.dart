import '../../../core/network/api_exception.dart';
import '../../../core/network/github_api.dart';
import '../../developer/domain/developer.dart';
import '../domain/repo.dart';

/// Repository layer: turns raw API JSON into Dart models.
class GitHubRepository {
  GitHubRepository(this._api);

  static const pageSize = 20;

  final GitHubApi _api;

  /// GET /search/repositories. Returns the page and whether more exist.
  Future<(List<Repo>, bool)> search(
    String q, {
    String sort = '',
    int page = 1,
  }) async {
    final data =
        await _api.get(
              '/search/repositories',
              query: {
                'q': q,
                if (sort.isNotEmpty) 'sort': sort,
                if (sort.isNotEmpty) 'order': 'desc',
                'per_page': pageSize,
                'page': page,
              },
              maxAge: const Duration(minutes: 10),
            )
            as Map;
    final repos = _toRepos(data['items'] as List);
    // GitHub search never returns more than the first 1000 results.
    final total = data['total_count'] as int? ?? 0;
    final hasMore = page * pageSize < total && page * pageSize < 1000;
    return (repos, hasMore);
  }

  /// GET /users/{username}/repos
  Future<List<Repo>> userRepos(
    String username, {
    int page = 1,
    int perPage = pageSize,
    String sort = 'updated',
  }) async {
    final data =
        await _api.get(
              '/users/$username/repos',
              query: {'sort': sort, 'per_page': perPage, 'page': page},
            )
            as List;
    return _toRepos(data);
  }

  /// GET /users/{username}
  Future<Developer> user(String username) async {
    final data = await _api.get('/users/$username') as Map;
    return Developer.fromJson(Map<String, dynamic>.from(data));
  }

  /// GET /repos/{owner}/{repo}
  Future<Repo> repo(String fullName) async {
    final data = await _api.get('/repos/$fullName') as Map;
    return Repo.fromJson(Map<String, dynamic>.from(data));
  }

  /// GET /repos/{owner}/{repo}/readme, already rendered to HTML by GitHub.
  /// Returns null when the repository has no README.
  Future<String?> readmeHtml(String fullName) async {
    try {
      return await _api.get(
            '/repos/$fullName/readme',
            accept: 'application/vnd.github.html+json',
            maxAge: const Duration(hours: 6),
          )
          as String;
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.notFound) return null;
      rethrow;
    }
  }

  /// GET /repos/{owner}/{repo}/languages -> {language: bytes}
  Future<Map<String, int>> languages(String fullName) async {
    final data =
        await _api.get(
              '/repos/$fullName/languages',
              maxAge: const Duration(hours: 24),
            )
            as Map;
    return data.map((k, v) => MapEntry(k as String, v as int));
  }

  /// Adds up the language bytes of several repositories.
  Future<Map<String, int>> totalLanguages(Iterable<String> fullNames) async {
    final results = await Future.wait(fullNames.map(languages));
    return sumLanguages(results);
  }

  static Map<String, int> sumLanguages(Iterable<Map<String, int>> maps) {
    final total = <String, int>{};
    for (final map in maps) {
      map.forEach((language, bytes) {
        total[language] = (total[language] ?? 0) + bytes;
      });
    }
    return total;
  }

  List<Repo> _toRepos(List<dynamic> items) => [
    for (final item in items)
      Repo.fromJson(Map<String, dynamic>.from(item as Map)),
  ];
}
