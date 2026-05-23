import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/wrong_question_model.dart';

class WrongQuestionRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<int> getMyStatistics() async {
    try {
      final response = await _dio.get('/v1/wrong-questions/statistics');
      return response.data['pending'] ?? 0;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<WrongQuestionModel>> getMyWrongQuestions({int page = 1, int limit = 50}) async {
    try {
      final response = await _dio.get('/v1/wrong-questions', queryParameters: {'page': page, 'limit': limit});
      
      // DioClient đã bóc tách 'data' rồi nên response.data chính là List hoặc Map tùy API trả về.
      final data = (response.data is List) ? response.data as List : (response.data['data'] as List? ?? []);
      
      return data.map((e) => WrongQuestionModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> submitRetry(String wrongQuestionId, String chosenOption) async {
    try {
      final response = await _dio.post(
        '/v1/wrong-questions/$wrongQuestionId/submit',
        data: {'chosenOption': chosenOption},
      );
      return response.data['success'] == true;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearAll() async {
    try {
      await _dio.delete('/v1/wrong-questions/clear/all');
    } catch (e) {
      rethrow;
    }
  }
}
