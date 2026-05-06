import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/flashcard_set.entity.dart';
import '../domain/entities/flashcard_card.entity.dart';

// Tạm thời tạo các provider rỗng và service mock để fix lỗi biên dịch sau khi gỡ Firebase
// Sẽ rebuild hoàn chỉnh ở các phase tiếp theo theo chuẩn Clean Architecture

final flashcardSetsProvider = FutureProvider<List<FlashcardSet>>((ref) async {
  return [];
});

final flashcardCardsProvider = FutureProvider.family<List<FlashcardCard>, String>((ref, setId) async {
  return [];
});

final flashcardProgressProvider = StreamProvider.family<Map<String, int>, String>((ref, setId) {
  return Stream.value({'completed': 0, 'total': 0});
});

class FlashcardService {
  String? get userId => null;

  Future<List<FlashcardSet>> getAllFlashcardSetsFuture() async => [];
  Future<List<FlashcardSet>> getSavedSetsFuture(String userId) async => [];
  Future<List<FlashcardSet>> getSetsCreatedByFuture(String userId) async => [];
  
  Stream<List<FlashcardSet>> getAllFlashcardSetsStream() => Stream.value([]);
  Stream<List<FlashcardSet>> getSetsCreatedBy(String userId) => Stream.value([]);
  Stream<List<FlashcardSet>> getPublicFlashcardSets() => Stream.value([]);
  
  Future<Map<String, int>> getProgressOfSetFuture(String setId) async => {'completed': 0, 'total': 0};
  Stream<Map<String, int>> getProgressStreamOfSet(String setId) => Stream.value({'completed': 0, 'total': 0});
  
  Future<void> toggleSaveSet(String setId) async {}
  
  Future<String> addFlashcardSet(FlashcardSet set) async => '';
  Future<void> addCard(String setId, FlashcardCard card) async {}
  
  Future<void> updateProgress(String cardId, {bool? isCompleted, bool? isMarked}) async {}
  Stream<List<FlashcardCard>> getCards(String setId) => Stream.value([]);
}
