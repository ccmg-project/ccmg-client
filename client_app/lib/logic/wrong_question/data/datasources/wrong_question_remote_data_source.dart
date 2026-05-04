import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/wrong_question_model.dart';

class WrongQuestionRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<List<ExamHistorySummaryModel>> getMyHistories() async {
    try {
      final response = await _dio.get('/v1/users/me/exam-history');
      final data = response.data as List;
      return data.map((e) => ExamHistorySummaryModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<WrongQuestionModel>> getWrongQuestionsFromHistory(String historyId) async {
    try {
      final response = await _dio.get('/v1/exams/history/$historyId');

      final answers = response.data['answers'] as List? ?? [];

      final wrongAnswers = answers.where((a) => a['isCorrect'] == false).toList();
      return wrongAnswers.map((e) => WrongQuestionModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
