import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_model.dart';
import '../../../user/data/models/user_model.dart';

class AuthRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<AuthModel> login(String email, String password) async {
    try {
      final response = await _dio.post('/v1/auth/login', data: {
        'email': email,
        'password': password,
      });
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }

  Future<AuthModel> register(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/v1/auth/register', data: data);
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }

  Future<AuthModel> zaloLogin(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/v1/auth/zalo-login', data: data);
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }

  Future<AuthModel> socialLogin(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/v1/auth/social-login', data: data);
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post('/v1/auth/logout', data: {
        'refreshToken': refreshToken,
      });
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('/v1/auth/me');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }
}
