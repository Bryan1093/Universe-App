/// Distinguishes network/API failure categories so the UI can show actionable messages.
enum ApiFailureKind {
  offline,
  rateLimited,
  serverError,
}

/// Typed wrapper for API responses so failures are never silently cached or
/// disguised as empty lists.
class ApiResult<T> {
  const ApiResult.ok(T this.data)
      : error = null,
        message = null;

  const ApiResult.fail(ApiFailureKind this.error, String this.message)
      : data = null;

  final T? data;
  final ApiFailureKind? error;
  final String? message;

  bool get isSuccess => error == null;
}
