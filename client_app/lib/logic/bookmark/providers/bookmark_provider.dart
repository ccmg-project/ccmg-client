import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/bookmark_remote_data_source.dart';
import '../data/repositories/bookmark_repository_impl.dart';
import '../domain/repositories/bookmark_repository.dart';
import '../../exam/domain/entities/listquestion.entity.dart';

final bookmarkRemoteDataSourceProvider = Provider<BookmarkRemoteDataSource>((ref) {
  return BookmarkRemoteDataSource();
});

final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  final dataSource = ref.watch(bookmarkRemoteDataSourceProvider);
  return BookmarkRepositoryImpl(dataSource);
});

final getMyBookmarksProvider = FutureProvider.autoDispose<List<ListQuestion>>((ref) async {
  final repository = ref.watch(bookmarkRepositoryProvider);
  return await repository.getMyBookmarks(limit: 100);
});

class BookmarkActionNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<bool> toggleBookmark(String questionId, bool isCurrentlyBookmarked) async {
    try {
      final repository = ref.read(bookmarkRepositoryProvider);
      bool success;
      if (isCurrentlyBookmarked) {
        success = await repository.unbookmarkQuestion(questionId);
      } else {
        success = await repository.bookmarkQuestion(questionId);
      }
      
      // KHÔNG invalidate ở đây vì nếu đang ở trang Review sẽ làm chớp màn hình và mất luôn câu đang đọc
      // ref.invalidate(getMyBookmarksProvider);
      return success;
    } catch (e) {
      return false;
    }
  }
}

final bookmarkActionNotifierProvider = NotifierProvider<BookmarkActionNotifier, void>(BookmarkActionNotifier.new);
