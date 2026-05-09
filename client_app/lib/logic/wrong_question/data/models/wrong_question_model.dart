import '../../domain/entities/wrong_question_entity.dart';

class ExamHistorySummaryModel {
  final String id;
  final int totalQuestions;
  final int correctCount;

  ExamHistorySummaryModel({
    required this.id,
    required this.totalQuestions,
    required this.correctCount,
  });

  factory ExamHistorySummaryModel.fromJson(Map<String, dynamic> json) {
    return ExamHistorySummaryModel(
      id: json['_id'] ?? json['id'] ?? '',
      totalQuestions: json['totalQuestions'] ?? 0,
      correctCount: json['correctCount'] ?? json['correctQuestions'] ?? 0,
    );
  }

  int get wrongCount => totalQuestions - correctCount;
}

class WrongQuestionModel extends WrongQuestionEntity {
  WrongQuestionModel({
    required super.id,
    required super.content,
    required super.options,
    required super.correctOptionIndex,
    required super.chosenOptionIndex,
    super.explanation,
  });

  factory WrongQuestionModel.fromJson(Map<String, dynamic> json) {
    // Ưu tiên đọc từ snapshot nếu BE trả về
    final snapshot = json['snapshot'];
    final question = snapshot is Map ? snapshot : (json['questionId'] is Map ? json['questionId'] : json);

    List<String> parsedOptions = [];
    int correctIdx = 0;

    if (question['options'] is List) {
      final listOpt = question['options'] as List;
      if (listOpt.isNotEmpty) {
        if (listOpt.first is Map) {
          for (int i = 0; i < listOpt.length; i++) {
            final opt = listOpt[i];
            if (opt is Map) {
              parsedOptions.add(opt['text']?.toString() ?? opt['content']?.toString() ?? '');
              if (opt['isCorrect'] == true) correctIdx = i;
            }
          }
        } else {
          parsedOptions = listOpt.map((e) => e.toString()).toList();
        }
      }
    }

    if (parsedOptions.isEmpty) {
      final ans = question['answers'] ?? json['answers'];
      if (ans is List) {
        parsedOptions = ans.map((e) => e.toString()).toList();
      } else if (ans is Map) {
        parsedOptions = [
          ans['A']?.toString() ?? '',
          ans['B']?.toString() ?? '',
          ans['C']?.toString() ?? '',
          ans['D']?.toString() ?? '',
        ].where((e) => e.isNotEmpty).toList();
      }

      var rawCorrect = question['correctIndex'] ?? json['correctIndex'];
      if (rawCorrect is String) correctIdx = int.tryParse(rawCorrect) ?? 0;
      if (rawCorrect is num) correctIdx = rawCorrect.toInt();
    }

    int chosenIdx = -1;
    var rawChosen = json['chosenOption'];
    if (rawChosen is String) {
      chosenIdx = int.tryParse(rawChosen) ?? -1;
      if (chosenIdx == -1) {
        if (rawChosen == 'A') chosenIdx = 0;
        if (rawChosen == 'B') chosenIdx = 1;
        if (rawChosen == 'C') chosenIdx = 2;
        if (rawChosen == 'D') chosenIdx = 3;
      }
    } else if (rawChosen is num) {
      chosenIdx = rawChosen.toInt();
    }

    return WrongQuestionModel(
      id: json['_id']?.toString() ?? question['_id']?.toString() ?? '',
      content: question['content'] ?? 'Nội dung câu hỏi',
      options: parsedOptions.isEmpty ? ['Đáp án A', 'Đáp án B', 'Đáp án C', 'Đáp án D'] : parsedOptions,
      correctOptionIndex: correctIdx,
      chosenOptionIndex: chosenIdx,
      explanation: question['explanation'],
    );
  }
}
