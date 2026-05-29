import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/exam.model.dart';
import '../models/listquestion.model.dart';
import '../models/exam_history.model.dart';

class ExamRemoteDataSource {
  final Dio _dio = DioClient().dio;
 

  Future<List<ExamModel>> getExamsByCategory(String category) async {
    try {
      final response = await _dio.get('/v1/exams', queryParameters: {'category': category});
      final List<dynamic> data = response.data;
      return data.map((json) => ExamModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải danh sách đề thi theo loại');
    }
  }

  Future<List<ExamModel>> getAllExams() async {
    try {
      final response = await _dio.get('/v1/exams');
      final List<dynamic> data = response.data;
      return data.map((json) => ExamModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải danh sách đề thi');
    }
  }

  Future<ExamModel> getExamDetails(String examId) async {
    try {
      final response = await _dio.get('/v1/exams/$examId');
      return ExamModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải chi tiết đề thi');
    }
  }


  Future<List<ListQuestionModel>> getQuestionsByCategory(String category) async {
    try {
      final response = await _dio.get('/v1/questions', queryParameters: {'category': category});
      final List<dynamic> data = response.data;
      return data.map((json) => ListQuestionModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải danh sách câu hỏi theo loại');
    }
  }

  Future<List<ListQuestionModel>> getQuestionsByTopic(String topicNumber, {int limit = 20}) async {
    try {
      final response = await _dio.get('/v1/questions/practice/topic/$topicNumber', queryParameters: {'limit': limit});
      final data = response.data;
      if (data is Map && data['data'] != null) {
        final List<dynamic> listData = data['data'];
        return listData.map((json) => ListQuestionModel.fromJson(json)).toList();
      } else if (data is List) {
        return data.map((json) => ListQuestionModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải danh sách câu hỏi theo chủ đề');
    }
  }

  Future<ListQuestionModel> getQuestionById(String questionId) async {
    try {
      final response = await _dio.get('/v1/questions/$questionId');
      return ListQuestionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải câu hỏi');
    }
  }

  Future<Map<String, dynamic>> submitExam(String examId, Map<String, dynamic> submitData) async {
    try {
      final response = await _dio.post('/v1/exams/$examId/submit', data: submitData);
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi nộp bài thi');
    }
  }

  Future<List<ExamHistoryModel>> getMyHistory() async {
    try {
      final response = await _dio.get('/v1/users/me/exam-history');
      final List<dynamic> data = response.data;
      return data.map((json) => ExamHistoryModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải lịch sử thi');
    }
  }

  Future<List<ExamHistoryModel>> getHistoryByExam(String examId) async {
    try {
      final response = await _dio.get('/v1/exams/$examId/history');
      final List<dynamic> data = response.data;
      return data.map((json) => ExamHistoryModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải lịch sử đề thi');
    }
  }

  Future<void> bookmarkQuestion(String questionId) async {
    try {
      await _dio.post('/v1/bookmarks/bulk', data: {'ids': [questionId]});
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi lưu câu hỏi');
    }
  }

  Future<void> unbookmarkQuestion(String questionId) async {
    try {
      await _dio.delete('/v1/bookmarks', data: {'ids': [questionId]});
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi bỏ lưu câu hỏi');
    }
  }

  Future<List<ListQuestionModel>> getBookmarkedQuestions() async {
    try {
      final response = await _dio.get('/v1/bookmarks');
      final data = response.data;
      if (data is Map && data['data'] != null) {
        final List<dynamic> listData = data['data'];
        return listData.map((json) => ListQuestionModel.fromJson(json)).toList();
      } else if (data is List) {
        return data.map((json) => ListQuestionModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.error ?? e.message ?? 'Lỗi tải câu hỏi đã lưu');
    }
  }
}
