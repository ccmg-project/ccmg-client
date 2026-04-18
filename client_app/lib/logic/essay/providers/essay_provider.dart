import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/legacy.dart';
import '../essay_entity.dart';
import '../essay_usecase.dart';

class EssayState {
  final List<EssayPrompt> allEssays;
  final List<EssayPrompt> filteredList;
  final Map<String, List<EssayPrompt>> cache;
  final bool isLoading;
  final String currentGroup;
  
  // Trạng thái cho bài nộp (draft)
  final Map<String, String> contentDrafts; // essayId -> content
  final Map<String, List<String>> fileDrafts; // essayId -> filePaths

  EssayState({
    this.allEssays = const [],
    this.filteredList = const [],
    this.cache = const {},
    this.isLoading = false,
    this.currentGroup = "Kiến thức cơ sở",
    this.contentDrafts = const {},
    this.fileDrafts = const {},
  });

  EssayState copyWith({
    List<EssayPrompt>? allEssays,
    List<EssayPrompt>? filteredList,
    Map<String, List<EssayPrompt>>? cache,
    bool? isLoading,
    String? currentGroup,
    Map<String, String>? contentDrafts,
    Map<String, List<String>>? fileDrafts,
  }) {
    return EssayState(
      allEssays: allEssays ?? this.allEssays,
      filteredList: filteredList ?? this.filteredList,
      cache: cache ?? this.cache,
      isLoading: isLoading ?? this.isLoading,
      currentGroup: currentGroup ?? this.currentGroup,
      contentDrafts: contentDrafts ?? this.contentDrafts,
      fileDrafts: fileDrafts ?? this.fileDrafts,
    );
  }
}

final essayProvider = StateNotifierProvider<EssayNotifier, EssayState>((ref) {
  return EssayNotifier();
});

class EssayNotifier extends StateNotifier<EssayState> {
  EssayNotifier() : super(EssayState()) {
    // Tự động load danh sách khi khởi tạo
    init();
  }

  final EssayUsecase _usecase = EssayUsecase();

  Future<void> init() async {
    await loadEssays();
  }

  Future<void> loadEssays() async {
    state = state.copyWith(isLoading: true);
    try {
      final list = await _usecase.getEssayPrompts();
      debugPrint("📊 [EssayProvider] Tổng số câu hỏi nhận được: ${list.length}");
      
      final newCache = <String, List<EssayPrompt>>{};
      for (var item in list) {
        debugPrint("🔍 [EssayProvider] Câu hỏi ID: ${item.id}, Nhóm: '${item.group}'");
        if (!newCache.containsKey(item.group)) {
          newCache[item.group] = [];
        }
        newCache[item.group]!.add(item);
      }

      debugPrint("🎯 [EssayProvider] Nhóm hiện tại đang lọc: '${state.currentGroup}'");
      final filtered = newCache[state.currentGroup] ?? [];
      debugPrint("💡 [EssayProvider] Số câu sau khi lọc cho nhóm '${state.currentGroup}': ${filtered.length}");

      state = state.copyWith(
        allEssays: list,
        cache: newCache,
        filteredList: filtered,
        isLoading: false,
      );
    } catch (e) {
      debugPrint("❌ [EssayProvider] Lỗi khi load danh sách: $e");
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  void loadGroup(String group) {
    state = state.copyWith(
      currentGroup: group,
      filteredList: state.cache[group] ?? [],
    );
  }

  void applySearch(String keyword) {
    final query = keyword.toLowerCase();
    final source = state.cache[state.currentGroup] ?? [];

    final filtered = source.where((item) {
      return item.content.toLowerCase().contains(query) ||
             item.category.toLowerCase().contains(query);
    }).toList();

    state = state.copyWith(filteredList: filtered);
  }

  // Quản lý Drafts
  void updateDraft(String essayId, String content) {
    final newDrafts = Map<String, String>.from(state.contentDrafts);
    newDrafts[essayId] = content;
    state = state.copyWith(contentDrafts: newDrafts);
  }

  // Quản lý File đính kèm
  Future<void> selectFiles(String essayId) async {
    final paths = await _usecase.selectFiles();
    if (paths.isNotEmpty) {
      final newFiles = Map<String, List<String>>.from(state.fileDrafts);
      final currentFiles = newFiles[essayId] ?? [];
      newFiles[essayId] = [...currentFiles, ...paths];
      state = state.copyWith(fileDrafts: newFiles);
    }
  }

  void removeFile(String essayId, int index) {
    final newFiles = Map<String, List<String>>.from(state.fileDrafts);
    if (newFiles.containsKey(essayId)) {
      final list = List<String>.from(newFiles[essayId]!);
      list.removeAt(index);
      newFiles[essayId] = list;
      state = state.copyWith(fileDrafts: newFiles);
    }
  }

  // Nộp bài
  Future<bool> submitSubmission(String essayId) async {
    final content = state.contentDrafts[essayId] ?? "";
    final filePaths = state.fileDrafts[essayId] ?? [];
    
    if (content.isEmpty && filePaths.isEmpty) return false;

    try {
      final success = await _usecase.submitEssay(
        essayId: essayId,
        content: content,
        filePaths: filePaths,
      );
      
      if (success) {
        // Xóa draft sau khi nộp thành công
        final newDrafts = Map<String, String>.from(state.contentDrafts);
        newDrafts.remove(essayId);
        final newFiles = Map<String, List<String>>.from(state.fileDrafts);
        newFiles.remove(essayId);
        
        state = state.copyWith(
          contentDrafts: newDrafts,
          fileDrafts: newFiles,
        );
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
