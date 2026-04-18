import 'package:file_picker/file_picker.dart';

class EssayService {
  /// Chọn file từ thiết bị (không giới hạn định dạng)
  Future<List<String>> pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any, // Không giới hạn định dạng file
      );

      if (result != null && result.paths.isNotEmpty) {
        return result.paths.whereType<String>().toList();
      }
      return [];
    } catch (e) {
      // Có thể log lỗi ở đây
      return [];
    }
  }
}
