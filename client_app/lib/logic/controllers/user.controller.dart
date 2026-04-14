import 'package:client_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:client_app/logic/models/user.model.dart';

class UserController {
  static final UserController _instance = UserController._internal();
  factory UserController() => _instance;

  UserController._internal() : _dio = DioClient().dio;

  final Dio _dio;

  Future<UserModel?> getProfile() async {
    try {
      final response = await _dio.get('/v1/auth/me');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data['data'] ?? response.data;
        final userData = responseData['user'] ?? responseData;
        return UserModel.fromJson(userData);
      }
      return null;
    } on DioException catch (e) {
      debugPrint('🔥 Lỗi khi getProfile: ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('🔥 Lỗi khi getProfile: $e');
      return null;
    }
  }

  Future<String?> getDisplayName() async {
    final profile = await getProfile();
    if (profile != null) {
      return profile.name;
    }
    return null;
  }

  /// Cập nhật displayName trong Firestore (field "displayName")
  /// Cập nhật displayName trong Database
  Future<void> updateDisplayName(String newName) async {
    try {
      // Backend có API PATCH /v1/users/me với UpdateProfileRequestDto
      await _dio.patch('/v1/users/me', data: {
        'name': newName,
      });
      debugPrint('✅ updateDisplayName OK');
    } catch (e) {
      debugPrint('🔥 Lỗi khi updateDisplayName: $e');
      rethrow;
    }
  }

  /// Cập nhật toàn bộ thông tin profile
  Future<void> updateUserProfile(UserModel userModel) async {
    try {
      await _dio.patch('/v1/users/me', data: {
        'name': userModel.name,
        'phoneNumber': userModel.phoneNumber,
        'gender': userModel.gender,
        'bod': userModel.bod?.split('T')[0],
      });
      debugPrint('✅ updateUserProfile OK');
    } catch (e) {
      debugPrint('🔥 Lỗi khi updateUserProfile: $e');
      rethrow;
    }
  }
}
