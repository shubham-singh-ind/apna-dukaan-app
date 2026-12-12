import 'package:dio/dio.dart';

import '../config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Thin wrapper over Dio for the `/api/v1` JSON API.
///
/// * Adds `Authorization: Bearer <token>` when signed in.
/// * Unwraps the `{ data }` envelope and turns every failure into [ApiException].
/// * Calls [onUnauthorized] on a 401 (except for requests marked [skipAuthRedirect],
///   such as login, where 401 just means "wrong password").
class ApiClient {
  ApiClient({required this._tokens, required this._onUnauthorized, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: '${AppConfig.apiBaseUrl}/api/v1',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: {'Accept': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  static const skipAuthRedirect = 'skipAuthRedirect';

  final Dio _dio;
  final TokenStorage _tokens;
  final void Function() _onUnauthorized;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? body, bool skipAuth = false}) => _send(
    () => _dio.post<dynamic>(
      path,
      data: body,
      options: Options(extra: {skipAuthRedirect: skipAuth}),
    ),
  );

  Future<dynamic> patch(String path, {Object? body}) => _send(() => _dio.patch<dynamic>(path, data: body));

  Future<dynamic> put(String path, {Object? body}) => _send(() => _dio.put<dynamic>(path, data: body));

  Future<dynamic> delete(String path) => _send(() => _dio.delete<dynamic>(path));

  /// Multipart upload with progress (0.0–1.0).
  Future<dynamic> upload(
    String path, {
    required List<int> bytes,
    required String filename,
    required String contentType,
    void Function(double progress)? onProgress,
  }) {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename, contentType: DioMediaType.parse(contentType)),
    });
    return _send(
      () => _dio.post<dynamic>(
        path,
        data: form,
        onSendProgress: onProgress == null || bytes.isEmpty
            ? null
            : (sent, total) => onProgress(total > 0 ? sent / total : 0),
      ),
    );
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final res = await request();
      final body = res.data;
      return body is Map ? body['data'] : body;
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      if (error.isUnauthorized && e.requestOptions.extra[skipAuthRedirect] != true) _onUnauthorized();
      throw error;
    }
  }
}
