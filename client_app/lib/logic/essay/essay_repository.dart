import 'essay_api.dart';
import 'essay_entity.dart';

class EssayRepository {
  final EssayApi _api = EssayApi();

  Future<List<EssayPrompt>> getEssays() async {
    final rawList = await _api.fetchEssays();
    return rawList.map((e) => EssayPrompt.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<bool> submitSubmission({
    required String essayId,
    required String content,
    List<String> filePaths = const [],
  }) async {
    final response = await _api.submitEssay(
      essayId: essayId,
      content: content,
      filePaths: filePaths,
    );
    // Giả định backend trả về success: true hoặc ném lỗi nếu thất bại (Dio handles error)
    return response['success'] == true || response['id'] != null;
  }
}
