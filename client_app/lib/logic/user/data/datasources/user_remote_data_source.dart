import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

class UserRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<UserModel> updateMe(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/v1/users/me', data: data);
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi không xác định');
    }
  }
}
