import '../../../exam/domain/entities/listquestion.entity.dart';
import '../datasources/bookmark_remote_data_source.dart';
import '../../domain/repositories/bookmark_repository.dart';

class BookmarkRepositoryImpl implements BookmarkRepository {
  final BookmarkRemoteDataSource remoteDataSource;

  BookmarkRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<ListQuestion>> getMyBookmarks({int page = 1, int limit = 50}) async {
    return await remoteDataSource.getMyBookmarks(page: page, limit: limit);
  }

  @override
  Future<bool> bookmarkQuestion(String questionId) async {
    return await remoteDataSource.bookmarkQuestion(questionId);
  }

  @override
  Future<bool> unbookmarkQuestion(String questionId) async {
    return await remoteDataSource.unbookmarkQuestion(questionId);
  }
}
