import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/course.model.dart';

class CourseRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<List<CourseModel>> getAllCourses() async {
    try {
      final response = await _dio.get('/v1/courses');
      final List<dynamic> data = response.data;
      return data.map((json) => CourseModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải danh sách khóa học');
    }
  }

  Future<bool> checkCourseHasExams(String courseId) async {
    try {
      final response = await _dio.get('/v1/courses/$courseId/exams/exists');
      return response.data as bool;
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi kiểm tra đề thi');
    }
  }

  Future<CourseModel> getCourseById(String id) async {
    try {
      final response = await _dio.get('/v1/courses/$id');
      return CourseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải thông tin khóa học');
    }
  }
}
