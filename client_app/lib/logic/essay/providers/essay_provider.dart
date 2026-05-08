import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/entities/essay_entity.dart';
import '../domain/usecases/essay_usecase.dart';
import '../data/repositories/essay_repository_impl.dart';
import '../data/datasources/essay_remote_data_source.dart';

// 1. Trạng thái của Module Essay
class EssayState {
  final List<EssayPrompt> allEssays;
  final List<EssayPrompt> filteredList;
  final String currentCategory; // 'CO_SO' hoặc 'CHUYEN_MON'
  final String searchQuery;
  final bool isLoading;
  final String? error;

  EssayState({
    required this.allEssays,
    required this.filteredList,
    required this.currentCategory,
    required this.searchQuery,
    required this.isLoading,
    this.error,
  });

  factory EssayState.initial() {
    return EssayState(
      allEssays: [],
      filteredList: [],
      currentCategory: EssayCategory.basic, // Theo ENUM backend
      searchQuery: "",
      isLoading: true,
    );
  }

  EssayState copyWith({
    List<EssayPrompt>? allEssays,
    List<EssayPrompt>? filteredList,
    String? currentCategory,
    String? searchQuery,
    bool? isLoading,
    String? error,
  }) {
    return EssayState(
      allEssays: allEssays ?? this.allEssays,
      filteredList: filteredList ?? this.filteredList,
      currentCategory: currentCategory ?? this.currentCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// 2. Provider cho UseCase
final getEssaysUseCaseProvider = Provider((ref) {
  final repository = EssayRepositoryImpl(EssayRemoteDataSource());
  return GetEssaysUseCase(repository);
});

// 3. StateNotifier quản lý logic lọc theo Atomic design
final essayProvider = StateNotifierProvider<EssayNotifier, EssayState>((ref) {
  return EssayNotifier(ref.watch(getEssaysUseCaseProvider));
});

class EssayNotifier extends StateNotifier<EssayState> {
  final GetEssaysUseCase _getEssaysUseCase;

  EssayNotifier(this._getEssaysUseCase) : super(EssayState.initial()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final essays = await _getEssaysUseCase.call();
      state = state.copyWith(
        allEssays: essays,
        isLoading: false,
      );
      _filter();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Chuyển danh mục (CO_SO / CHUYEN_MON)
  void setCategory(String category) {
    state = state.copyWith(currentCategory: category);
    _filter();
  }

  // Tìm kiếm nội dung
  void applySearch(String query) {
    state = state.copyWith(searchQuery: query);
    _filter();
  }

  void _filter() {
    List<EssayPrompt> result = state.allEssays.where((item) {
      final matchGroup = item.category.trim() == state.currentCategory.trim();
      final matchSearch = item.content.toLowerCase().contains(state.searchQuery.toLowerCase()) || 
                          item.category.toLowerCase().contains(state.searchQuery.toLowerCase());
      return matchGroup && matchSearch;
    }).toList();

    state = state.copyWith(filteredList: result);
  }
}
