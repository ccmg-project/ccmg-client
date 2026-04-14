import 'package:client_app/logic/models/user.model.dart';
import 'package:client_app/core/network/dio_client.dart';
import 'package:client_app/core/services/token_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController();
});

class AuthController {
  final _dio = DioClient().dio;

  Future<UserModel> register({
    required String email,
    required String password,
    required String userName,
    required DateTime bod,
    required String phoneNumber,
    required String gender,
  }) async {
    try {
      final response = await _dio.post('/v1/auth/register', data: {
        'email': email,
        'password': password,
        'name': userName,
        'phoneNumber': phoneNumber,
        'gender': gender,
        'bod': bod.toIso8601String().split('T')[0], // yyyy-mm-dd
      });

      debugPrint('Register Response: ${response.data}');

      // Trả về UserModel từ payload đăng ký thay vì gọi signIn/getMe (bypass lỗi getMe báo 404)
      final responseData = response.data['data'] ?? response.data;
      final tokens = responseData['tokens'];

      if (tokens != null) {
        await TokenService.saveTokens(
          accessToken: tokens['accessToken'],
          refreshToken: tokens['refreshToken'],
        );
      }

      return UserModel.fromJson(responseData['user']);
    } on DioException catch (e) {
      debugPrint('🔥 TẠO TÀI KHOẢN LỖI: ${e.response?.data}');
      throw Exception('REGISTER_FAILED: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/v1/auth/login', data: {
        'email': email,
        'password': password,
      });

      debugPrint('Login Response: ${response.data}');
      
      final responseData = response.data['data'] ?? response.data;
      final tokens = responseData['tokens'];

      String? accessToken;
      String? refreshToken;

      if (tokens != null) {
        accessToken = tokens['accessToken'];
        refreshToken = tokens['refreshToken'];
      } else {
        accessToken = responseData['accessToken'];
        refreshToken = responseData['refreshToken'];
      }

      if (accessToken != null) {
        await TokenService.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
      } else {
        throw Exception('Không nhận được Access Token từ máy chủ');
      }

      return UserModel.fromJson(responseData['user']);
    } on DioException catch (e) {
      throw Exception('SIGNIN_FAILED: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('/v1/auth/me');
      final responseData = response.data['data'] ?? response.data;
      final userData = responseData['user'] ?? responseData;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw Exception('GET_ME_FAILED: ${e.response?.data?['message'] ?? e.message}');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> signOut() async {
    try {
      await _dio.post('/v1/auth/logout');
    } catch (e) {
      debugPrint('Lỗi khi gọi api logout, nhưng vẫn xoá token local: $e');
    } finally {
      await TokenService.clearTokens();
    }
  }
}
