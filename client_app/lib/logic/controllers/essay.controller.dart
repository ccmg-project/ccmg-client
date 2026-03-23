import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod/legacy.dart';
import '../models/essay.model.dart';

// Định nghĩa State
class EssayState {
  final Map<String, List<EssayModel>> cache;
  final List<EssayModel> filteredList;
  final bool isLoading;
  final String currentGroup;
  final Map<String, List<String>> userProgress;

  EssayState({
    this.cache = const {},
    this.filteredList = const [],
    this.isLoading = false,
    this.currentGroup = "Kiến thức cơ sở",
    this.userProgress = const {},
  });

  EssayState copyWith({
    Map<String, List<EssayModel>>? cache,
    List<EssayModel>? filteredList,
    bool? isLoading,
    String? currentGroup,
    Map<String, List<String>>? userProgress,
  }) {
    return EssayState(
      cache: cache ?? this.cache,
      filteredList: filteredList ?? this.filteredList,
      isLoading: isLoading ?? this.isLoading,
      currentGroup: currentGroup ?? this.currentGroup,
      userProgress: userProgress ?? this.userProgress,
    );
  }
}

// Tạo Provider toàn cục
final essayProvider = StateNotifierProvider<EssayController, EssayState>((ref) {
  return EssayController();
});

// Class Controller xử lý Logic
class EssayController extends StateNotifier<EssayState> {
  EssayController() : super(EssayState());

  final _db = FirebaseFirestore.instance;

  Future<void> loadGroup(String group) async {
    // ĐÃ LOAD → DÙNG CACHE
    if (state.cache.containsKey(group)) {
      state = state.copyWith(
        currentGroup: group,
        filteredList: state.cache[group]!,
      );
      return;
    }

    state = state.copyWith(isLoading: true);

    final snapshot = await _db
        .collection('essays')
        .where('group', isEqualTo: group)
        .get();

    final list = snapshot.docs
        .map(
          (doc) => EssayModel.fromFirestore(
            doc.data() as Map<String, dynamic>,
            doc.id,
          ),
        )
        .toList();

    final newCache = Map<String, List<EssayModel>>.from(state.cache);
    newCache[group] = list;

    state = state.copyWith(
      cache: newCache,
      filteredList: list,
      currentGroup: group,
      isLoading: false,
    );
  }

  void applySearch(String keyword) {
    final query = keyword.toLowerCase();
    final source = state.cache[state.currentGroup] ?? [];

    final filtered = source.where((item) {
      return item.content.toLowerCase().contains(query) ||
          item.keywords.any((k) => k.toLowerCase().contains(query));
    }).toList();

    state = state.copyWith(filteredList: filtered);
  }
}
