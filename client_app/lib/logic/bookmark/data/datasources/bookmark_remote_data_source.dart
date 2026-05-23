import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../exam/data/models/listquestion.model.dart';

class BookmarkRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<List<ListQuestionModel>> getMyBookmarks({int page = 1, int limit = 50}) async {
    try {
      // Giới hạn limit tối đa là 100 theo validation của BE (Max(100))
      // Thay đổi limit động từ 90 đến 100 để phá cache
      final dynamicLimit = 90 + (DateTime.now().millisecondsSinceEpoch % 11);
      final response = await _dio.get('/v1/bookmarks', queryParameters: {
        'page': page, 
        'limit': dynamicLimit,
      });
      
      final data = (response.data is List) ? response.data as List : (response.data['data'] as List? ?? []);
      
      return data.map((e) => ListQuestionModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> bookmarkQuestion(String questionId) async {
    try {
      final response = await _dio.post('/v1/bookmarks/bulk', data: {'ids': [questionId]});
      return response.data['bookmarked'] == true || response.data['success'] == true;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> unbookmarkQuestion(String questionId) async {
    try {
      final response = await _dio.delete('/v1/bookmarks', data: {'ids': [questionId]});
      return response.data['bookmarked'] == false || response.data['success'] == true;
    } catch (e) {
      rethrow;
    }
  }
}
