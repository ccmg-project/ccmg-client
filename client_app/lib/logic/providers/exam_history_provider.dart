import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:flutter_riverpod/legacy.dart';

class ExamHistoryNotifier extends StateNotifier<List<ExamHistory>> {
  ExamHistoryNotifier() : super([]);

  void setHistories(List<ExamHistory> data) {
    state = data;
  }

  bool isCompleted(String examId) {
    return state.any((h) => h.examId == examId);
  }
}

/// Provider
final examHistoryProvider =
    StateNotifierProvider<ExamHistoryNotifier, List<ExamHistory>>(
      (ref) => ExamHistoryNotifier(),
    );
