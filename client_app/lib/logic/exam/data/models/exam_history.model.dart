import '../../domain/entities/exam_history.entity.dart';

class ExamHistoryModel extends ExamHistory {
  ExamHistoryModel({
    required super.id,
    required super.userId,
    required super.examId,
    required super.submissionTime,
    required super.score,
    required super.correctCount,
    required super.totalQuestions,
    required super.timeTakenSeconds,
    required super.userAnswers,
  });

  factory ExamHistoryModel.fromJson(Map<String, dynamic> json) {
    Map<String, String?> convertedAnswers = {};
    if (json['answers'] is List) {
      for (var ans in json['answers']) {
        if (ans is Map) {
          final qId = ans['questionId']?.toString();
          String? chosen = ans['chosenOption']?.toString();
          if (chosen != null && chosen.length == 1) {
            int code = chosen.codeUnitAt(0);
            if (code >= 65 && code <= 90) {
              // Convert A -> 0, B -> 1...
              chosen = (code - 65).toString();
            }
          }
          if (qId != null) {
            convertedAnswers[qId] = chosen;
          }
        }
      }
    } else if (json['userAnswers'] is Map) {
      convertedAnswers = Map<String, String?>.from(json['userAnswers']);
    }

    return ExamHistoryModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      examId: json['examId']?.toString() ?? '',
      submissionTime: json['submissionTime'] != null
          ? DateTime.tryParse(json['submissionTime']) ?? DateTime.now()
          : (json['submittedAt'] != null 
              ? DateTime.tryParse(json['submittedAt']) ?? DateTime.now()
              : DateTime.now()),
      score: (json['score'] as num? ?? 0).toInt(),
      correctCount: (json['correctQuestions'] as num? ?? json['correctCount'] as num? ?? 0).toInt(),
      totalQuestions: (json['totalQuestions'] as num? ?? 0).toInt(),
      timeTakenSeconds: (json['timeTakenSeconds'] as num? ?? 0).toInt(),
      userAnswers: convertedAnswers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'examId': examId,
      'score': score,
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'timeTakenSeconds': timeTakenSeconds,
      'userAnswers': userAnswers,
    };
  }
}
