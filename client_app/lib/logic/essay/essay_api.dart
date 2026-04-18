import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/dio_client.dart';

class EssayApi {
  final Dio _dio = DioClient().dio;

  Future<List<dynamic>> fetchEssays() async {
    debugPrint("🌐 [EssayApi] Đang kết nối tới: ${_dio.options.baseUrl}/essays");
    try {
      final response = await _dio.get('/essays');
      debugPrint("✅ [EssayApi] Lấy dữ liệu thành công: ${response.data.length} câu hỏi.");
      return response.data as List<dynamic>;
    } catch (e) {
      debugPrint("❌ [EssayApi] Lỗi chi tiết: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> submitEssay({
    required String essayId,
    required String content,
    List<String> filePaths = const [],
  }) async {
    final formData = FormData.fromMap({
      'essayId': essayId,
      'content': content,
    });

    if (filePaths.isNotEmpty) {
      for (var path in filePaths) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(path),
        ));
      }
    }

    debugPrint("📤 [EssayApi] Đang nộp bài tự luận lên NestJS...");
    final response = await _dio.post(
      '/essays',
      data: formData,
    );
    debugPrint("🎉 [EssayApi] Kết quả nộp bài: ${response.data}");

    return response.data as Map<String, dynamic>;
  }
}
