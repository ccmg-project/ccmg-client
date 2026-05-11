import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/essay_model.dart';

class EssayRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<List<EssayPromptModel>> getEssays() async {
    try {
      final response = await _dio.get('/v1/essays');
      final List<dynamic> data = response.data;
      return data.map((json) => EssayPromptModel.fromJson(json)).toList();
    } on DioException {
      rethrow;
    }
  }
}
