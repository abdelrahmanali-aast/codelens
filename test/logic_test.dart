import 'package:codelens/core/network/api_exception.dart';
import 'package:codelens/core/network/github_api.dart';
import 'package:codelens/core/utils/formatters.dart';
import 'package:codelens/features/auth/presentation/auth_widgets.dart';
import 'package:codelens/features/portfolio/domain/portfolio.dart';
import 'package:codelens/features/repositories/data/github_repository.dart';
import 'package:codelens/features/repositories/domain/repo.dart';
import 'package:codelens/features/repositories/presentation/home_screen.dart';
import 'package:codelens/features/repositories/presentation/search_screen.dart';
import 'package:codelens/features/saved/domain/saved_repo.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('Repo and SavedRepo survive a JSON round trip', () {
    final repo = Repo.fromJson(repoJson(7, 'lens'));
    expect(Repo.fromJson(repo.toJson()).toJson(), repo.toJson());

    final saved = SavedRepo(
      repo: repo,
      note: 'nice',
      savedAt: DateTime(2026, 1, 2),
    );
    final copy = SavedRepo.fromJson(saved.toJson());
    expect(copy.note, 'nice');
    expect(copy.savedAt, saved.savedAt);
    expect(copy.repo.fullName, 'octo/lens');
  });

  test('portfolio select, limit, reorder and share text', () {
    var portfolio = const Portfolio(githubUsername: 'octo', bio: 'Hi');
    for (var i = 1; i <= 8; i++) {
      portfolio = portfolio.toggle(Repo.fromJson(repoJson(i, 'r$i')));
    }
    expect(portfolio.projects.length, Portfolio.maxProjects);

    portfolio = portfolio.reorder(0, 3);
    expect(portfolio.projects.map((p) => p.id), [2, 3, 1, 4, 5, 6]);

    portfolio = portfolio.toggle(portfolio.projects.first);
    expect(portfolio.projects.first.id, 3);

    final copy = Portfolio.fromJson(portfolio.toJson());
    expect(copy.projects.map((p) => p.id), [3, 1, 4, 5, 6]);

    final text = portfolio.shareText('Octo', const [MapEntry('Dart', 100)]);
    expect(text, contains('https://github.com/octo/r3'));
    expect(text, contains('Dart 100%'));
  });

  test('language percentages add up and group small ones', () {
    final result = languagePercentages({
      'a': 50,
      'b': 30,
      'c': 10,
      'd': 10,
    }, maxSlices: 2);
    expect(result.map((e) => e.key), ['a', 'b', 'Other']);
    expect(result.fold<double>(0, (s, e) => s + e.value), closeTo(100, 0.001));
    expect(languagePercentages({}), isEmpty);
  });

  test('formatting, validation and queries', () {
    expect(compactNumber(950), '950');
    expect(compactNumber(1500), '1.5k');
    expect(compactNumber(2000000), '2M');
    expect(isValidGitHubUsername('flutter'), isTrue);
    expect(isValidGitHubUsername('a/b'), isFalse);
    expect(validateEmail('a@b.com'), isNull);
    expect(validateEmail('a@b'), isNotNull);
    expect(validatePassword('12345'), isNotNull);
    expect(buildSearchQuery(' chat ', 'C++'), 'chat language:"C++"');
    expect(buildSearchQuery('', 'Any'), '');
    expect(
      HomeScreen.weeklyQuery(DateTime(2026, 3, 5)).q,
      'created:>2026-02-26',
    );
  });

  group('GitHub API', () {
    test('caches responses and falls back to them when offline', () async {
      final github = FakeGitHub();
      final api = await github.api();
      final repository = GitHubRepository(api);

      expect((await repository.repo('octo/lens')).name, 'lens');
      await repository.repo('octo/lens');
      expect(github.calls, 1);

      github.offline = true;
      api.refresh();
      expect((await repository.repo('octo/lens')).name, 'lens');
      expect(github.calls, 2);

      await expectLater(
        repository.repo('octo/other'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.offline,
          ),
        ),
      );
    });

    test('recognises rate limit and missing README', () async {
      final limited = DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 403,
          headers: Headers.fromMap({
            'x-ratelimit-remaining': ['0'],
          }),
        ),
      );
      expect(GitHubApi.toApiException(limited).type, ApiErrorType.rateLimit);

      final github = FakeGitHub();
      final repository = GitHubRepository(await github.api());
      expect(await repository.readmeHtml('octo/missing'), isNull);
    });

    test('adds language bytes of several repositories', () async {
      final repository = GitHubRepository(await FakeGitHub().api());
      final total = await repository.totalLanguages(['octo/lens', 'octo/two']);
      expect(total, {'Dart': 200, 'Shell': 20});
    });
  });
}
