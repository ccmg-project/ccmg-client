import 'essay_entity.dart';
import 'essay_repository.dart';
import 'essay_service.dart';

class EssayUsecase {
  final EssayRepository _repository = EssayRepository();
  final EssayService _service = EssayService();

  /// Lấy danh sách đề bài từ backend
  Future<List<EssayPrompt>> getEssayPrompts() async {
    return await _repository.getEssays();
  }

  /// Chọn file đính kèm
  Future<List<String>> selectFiles() async {
    return await _service.pickFiles();
  }

  /// Thực hiện nộp bài
  Future<bool> submitEssay({
    required String essayId,
    required String content,
    List<String> filePaths = const [],
  }) async {
    return await _repository.submitSubmission(
      essayId: essayId,
      content: content,
      filePaths: filePaths,
    );
  }
}
