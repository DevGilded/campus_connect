import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../core/network/dio_client.dart';
import '../main.dart' show navigatorKey;

typedef JsonMap = Map<String, dynamic>;

class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_data');
      await DioClient.clearToken();
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
    handler.next(err);
  }
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal() {
    _init();
  }

  late final Dio _dio;

  void _init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(_AuthInterceptor());
  }

  // LOGIN
  Future<JsonMap> login(String email, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final data = response.data['data'] as JsonMap;
    await _saveAuthData(data);
    return data['user'] as JsonMap;
  }

  // REGISTER
  Future<JsonMap> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        if (studentId != null && studentId.isNotEmpty) 'student_id': studentId,
      },
    );
    final data = response.data['data'] as JsonMap;
    await _saveAuthData(data);
    return data['user'] as JsonMap;
  }

  // GET CURRENT USER
  Future<JsonMap> getMe() async {
    final response = await _dio.get('/auth/me');
    final user = response.data['data'] as JsonMap;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user));
    return user;
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Ignore API errors — always clear local state
    }
    await clearAuthData();
  }

  // UPDATE PROFILE
  Future<JsonMap> updateProfile({String? name, String? studentId}) async {
    final response = await _dio.put(
      '/auth/profile',
      data: {
        if (name != null) 'name': name,
        if (studentId != null) 'student_id': studentId,
      },
    );
    final user = response.data['data'] as JsonMap;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user));
    return user;
  }

  // CACHED USER
  Future<JsonMap?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('user_data');
    return json != null ? jsonDecode(json) as JsonMap : null;
  }

  // HELPERS
  Future<void> _saveAuthData(JsonMap data) async {
    final prefs = await SharedPreferences.getInstance();
    final token = data['token'] as String;
    await prefs.setString('auth_token', token);
    await prefs.setString('user_data', jsonEncode(data['user']));
    await DioClient.saveToken(token);
  }

  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await DioClient.clearToken();
  }
}

