import 'package:dio/dio.dart';

import 'api_cache.dart';
import 'api_exception.dart';

/// Thin wrapper around the public GitHub REST API (no token needed).
class GitHubApi {
  GitHubApi(this._dio, this._cache) {
    _dio.options
      ..baseUrl = 'https://api.github.com'
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 20)
      ..headers = {
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'CodeLens',
      };
  }

  final Dio _dio;
  final ApiCache _cache;

  /// GET request with caching:
  /// 1. a fresh cached copy is returned without calling the network;
  /// 2. if the request fails (offline / rate limit) an old copy is used;
  /// 3. otherwise an [ApiException] is thrown.
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Duration maxAge = const Duration(minutes: 30),
    String? accept,
  }) async {
    final key = Uri(
      path: path,
      queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
    ).toString();

    final fresh = _cache.read(key, maxAge: maxAge);
    if (fresh != null) return fresh;

    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: query,
        options: accept == null
            ? null
            : Options(
                headers: {'Accept': accept},
                responseType: ResponseType.plain,
              ),
      );
      await _cache.write(key, response.data);
      return response.data;
    } on DioException catch (e) {
      final error = toApiException(e);
      final old = _cache.read(key);
      if (old != null && error.type != ApiErrorType.notFound) return old;
      throw error;
    }
  }

  /// Makes the next requests go to the network again (pull-to-refresh).
  void refresh() => _cache.markAllStale();

  static ApiException toApiException(DioException e) {
    final response = e.response;
    if (response == null) {
      return const ApiException(
        ApiErrorType.offline,
        'No internet connection. Check your network and try again.',
      );
    }
    final status = response.statusCode;
    final remaining = response.headers.value('x-ratelimit-remaining');
    if (status == 429 || (status == 403 && remaining == '0')) {
      final reset = int.tryParse(
        response.headers.value('x-ratelimit-reset') ?? '',
      );
      var when = 'in a little while';
      if (reset != null) {
        final t = DateTime.fromMillisecondsSinceEpoch(reset * 1000);
        when =
            'at ${t.hour.toString().padLeft(2, '0')}:'
            '${t.minute.toString().padLeft(2, '0')}';
      }
      return ApiException(
        ApiErrorType.rateLimit,
        'GitHub rate limit reached. Please try again $when.',
      );
    }
    if (status == 404) {
      return const ApiException(ApiErrorType.notFound, 'Not found on GitHub.');
    }
    return ApiException(
      ApiErrorType.unknown,
      'GitHub request failed (error $status).',
    );
  }
}
