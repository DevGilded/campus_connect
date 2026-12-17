import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/student_model.dart';

typedef JsonMap = Map<String, dynamic>;

class StudentRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Never _rethrowAppException(DioException e) {
    if (e.error is AppException) throw e.error as AppException;
    throw DioClient.mapError(e);
  }

  Future<JsonMap> getStudents({
    int page = 1,
    String? search,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.students,
        queryParameters: {
          'page': page,
          'per_page': ApiConstants.defaultPerPage,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      final data = response.data as JsonMap;
      final meta = data['meta'] as JsonMap?;
      final items = (data['data'] as List)
          .map((e) => StudentModel.fromJson(e as JsonMap))
          .toList();

      return {
        'students': items,
        'total': (meta?['total'] ?? data['total'] ?? items.length) as int,
        'last_page': (meta?['last_page'] ?? data['last_page'] ?? 1) as int,
      };
    } on DioException catch (e) {
      _rethrowAppException(e);
    }
  }

  Future<StudentModel> getStudent(int id) async {
    try {
      final response = await _dio.get(ApiConstants.student(id));
      final payload = response.data as JsonMap;
      final json = (payload['data'] is JsonMap)
          ? payload['data'] as JsonMap
          : payload;
      return StudentModel.fromJson(json);
    } on DioException catch (e) {
      _rethrowAppException(e);
    }
  }

  Future<StudentModel> createStudent(JsonMap data) async {
    try {
      final response = await _dio.post(ApiConstants.students, data: data);
      return StudentModel.fromJson(response.data['data'] as JsonMap);
    } on DioException catch (e) {
      _rethrowAppException(e);
    }
  }

  Future<StudentModel> updateStudent(int id, JsonMap data) async {
    try {
      final response = await _dio.put(ApiConstants.student(id), data: data);
      return StudentModel.fromJson(response.data['data'] as JsonMap);
    } on DioException catch (e) {
      _rethrowAppException(e);
    }
  }

  Future<void> deleteStudent(int id) async {
    try {
      await _dio.delete(ApiConstants.student(id));
    } on DioException catch (e) {
      _rethrowAppException(e);
    }
  }
}
