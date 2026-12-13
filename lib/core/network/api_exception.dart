import 'package:dio/dio.dart';

/// What went wrong, so the UI can say it in the user's language (`AppText.apiError`).
enum ApiErrorKind {
  timeout,
  offline,
  cancelled,

  /// The server answered with an error. [ApiException.fromServer] says whether it sent a message.
  http,
}

/// The only error type the UI needs to know about. [message] is English and safe to show as-is;
/// screens show `context.l10n.apiError(e)`, which translates it.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
    this.kind = ApiErrorKind.http,
    this.fromServer = true,
  });

  final String message;
  final int? statusCode;
  final ApiErrorKind kind;

  /// true = [message] is the server's own text; false = a generic message picked from the status code.
  final bool fromServer;

  /// Per-field validation messages from the server (Zod `fieldErrors`).
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isNetwork => kind == ApiErrorKind.offline || kind == ApiErrorKind.timeout;

  /// Map any Dio failure to a friendly [ApiException].
  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server is taking too long. Please try again.', kind: ApiErrorKind.timeout);
      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection. Check your network and try again.',
          kind: ApiErrorKind.offline,
        );
      case DioExceptionType.cancel:
        return const ApiException('Request cancelled.', kind: ApiErrorKind.cancelled);
      default:
        break;
    }

    final status = e.response?.statusCode;
    final data = e.response?.data;
    String? message;
    final fields = <String, String>{};
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      message = err['message'] as String?;
      final details = err['details'];
      if (details is Map && details['fieldErrors'] is Map) {
        (details['fieldErrors'] as Map).forEach((key, value) {
          if (value is List && value.isNotEmpty) fields['$key'] = '${value.first}';
        });
      }
    }
    if (fields.isNotEmpty && (message == null || message == 'Validation failed')) {
      message = fields.values.first;
    }
    final fromServer = message != null;
    message ??= switch (status) {
      401 => 'Please sign in again.',
      404 => 'Not found.',
      429 => 'Too many attempts. Please wait a few minutes.',
      _ when status != null && status >= 500 => 'Something went wrong on our side. Please try again.',
      _ => 'Something went wrong. Please try again.',
    };
    return ApiException(message, statusCode: status ?? 0, fieldErrors: fields, fromServer: fromServer);
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
