enum ApiErrorType { offline, rateLimit, notFound, unknown }

/// A GitHub API error with a message that can be shown to the user.
class ApiException implements Exception {
  const ApiException(this.type, this.message);

  final ApiErrorType type;
  final String message;

  @override
  String toString() => message;
}
