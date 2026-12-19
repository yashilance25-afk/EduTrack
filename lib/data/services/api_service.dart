import 'package:dio/dio.dart';

class ApiResult {
  final int statusCode;
  final String message;
  const ApiResult(this.statusCode, this.message);
}

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  const ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

/// Central REST client (separate from Firestore SDK calls).
/// 10.0.2.2 is the Android emulator's alias for the host machine.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'http://10.0.2.2:3000',
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ));
  final Dio _dio;

  Future<ApiResult> get(String path) => _send('GET', path);
  Future<ApiResult> post(String path, {Object? data, Map<String, dynamic>? headers}) =>
      _send('POST', path, data: data, headers: headers);
  Future<ApiResult> put(String path, {Object? data}) => _send('PUT', path, data: data);
  Future<ApiResult> delete(String path) => _send('DELETE', path);

  Future<ApiResult> _send(String method, String path,
      {Object? data, Map<String, dynamic>? headers}) async {
    try {
      final r = await _dio.request(path,
          data: data, options: Options(method: method, headers: headers));
      return ApiResult(r.statusCode ?? 200, _msg(r.data, 'OK'));
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code != null && code >= 400 && code < 500) {
        throw ApiException(_msg(e.response?.data, 'The request was invalid.'), code);
      }
      if (code != null && code >= 500) {
        throw ApiException('The server had a problem. Please try again.', code);
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const ApiException('Cannot reach the server. Check your connection.');
      }
      throw const ApiException('Unexpected response from the server.');
    }
  }

  String _msg(dynamic body, String fallback) =>
      body is Map && body['message'] is String ? body['message'] as String : fallback;
}
