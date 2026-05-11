import '../../../exam/domain/entities/listquestion.entity.dart';

abstract class BookmarkRepository {
  Future<List<ListQuestion>> getMyBookmarks({int page = 1, int limit = 50});
  Future<bool> bookmarkQuestion(String questionId);
  Future<bool> unbookmarkQuestion(String questionId);
}
