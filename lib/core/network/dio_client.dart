import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

class DioClient {
  static final DioClient _instance = DioClient._();
  factory DioClient() => _instance;
  DioClient._();

  static const _storage = FlutterSecureStorage();
  static String? _memoryToken;

  static Future<void> saveToken(String token) async {
    _memoryToken = token;
    try {
      await _storage.write(key: 'auth_token', value: token);
    } catch (_) {}
  }

  static Future<String?> readToken() async {
    try {
      return await _storage.read(key: 'auth_token') ?? _memoryToken;
    } catch (_) {
      return _memoryToken;
    }
  }

  static Future<void> clearToken() async {
    _memoryToken = null;
    try {
      await _storage.delete(key: 'auth_token');
    } catch (_) {}
  }

  late final Dio _dio = _buildDio();
  Dio get dio => _dio;

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.reject(
            e.copyWith(error: mapError(e)),
          );
        },
      ),
    );

    dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );

    return dio;
  }

  static AppException mapError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const NetworkException('Connection timed out. Check your network.');
      case DioExceptionType.connectionError:
        return const NetworkException('No internet connection.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final data = e.response?.data;
        final msg = (data is Map ? data['message'] as String? : null) ?? 'Server error';
        final errors = data is Map ? data['errors'] as Map<String, dynamic>? : null;
        if (status >= 500) return ServerException(msg);
        return ClientException(msg, status, errors: errors);
      default:
        return UnknownException(e.message ?? 'An unexpected error occurred.');
    }
  }
}
