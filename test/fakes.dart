import 'dart:convert';
import 'dart:typed_data';

import 'package:codelens/core/network/api_cache.dart';
import 'package:codelens/core/network/github_api.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> repoJson(int id, String name) => {
  'id': id,
  'name': name,
  'full_name': 'octo/$name',
  'owner': {'login': 'octo', 'avatar_url': ''},
  'description': 'A test repository',
  'language': 'Dart',
  'stargazers_count': 10,
  'forks_count': 2,
  'open_issues_count': 1,
  'default_branch': 'main',
  'html_url': 'https://github.com/octo/$name',
  'fork': false,
};

/// Replaces the network in tests only.
class FakeGitHub implements HttpClientAdapter {
  int calls = 0;
  bool offline = false;
  final paths = <Uri>[];

  Future<GitHubApi> api() async {
    SharedPreferences.setMockInitialValues({});
    final dio = Dio()..httpClientAdapter = this;
    return GitHubApi(dio, ApiCache(await SharedPreferences.getInstance()));
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    paths.add(options.uri);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final path = options.uri.path;
    final Object body;
    if (path.endsWith('/languages')) {
      body = {'Dart': 100, 'Shell': 10};
    } else if (path == '/search/repositories') {
      body = {
        'total_count': 1,
        'items': [repoJson(1, 'found')],
      };
    } else if (path == '/repos/octo/lens') {
      body = repoJson(1, 'lens');
    } else {
      return ResponseBody.fromString('{}', 404);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
