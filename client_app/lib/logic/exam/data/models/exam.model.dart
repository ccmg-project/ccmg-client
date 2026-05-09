import '../../domain/entities/exam.entity.dart';

class ExamModel extends Exam {
  ExamModel({
    required super.id,
    required super.name,
    required super.category,
    required super.questions,
    required super.durationSeconds,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> rawQuestions = {};

    if (json['questions'] is List) {
      for (var q in json['questions']) {
        if (q is Map) {
          final qData = q['questionId'];
          String qId = '';
          if (qData is Map) {
            qId = qData['_id']?.toString() ?? qData['id']?.toString() ?? '';
            if (qId.isNotEmpty) {
              rawQuestions[qId] = qData; // Lưu lại dữ liệu populate
            }
          } else {
            qId = qData?.toString() ?? '';
            if (qId.isNotEmpty) rawQuestions[qId] = true;
          }
        } else {
          rawQuestions[q.toString()] = true;
        }
      }
    } else if (json['questions'] is Map) {
      rawQuestions = Map<String, dynamic>.from(json['questions']);
    }

    final int duration =
        int.tryParse(json['time']?.toString() ?? json['durationMinutes']?.toString() ?? '0') ?? 0;

    return ExamModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'CO_SO').toString(),
      questions: rawQuestions,
      durationSeconds: duration,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'durationMinutes': durationSeconds,
      'questions': questions,
    };
  }
}
