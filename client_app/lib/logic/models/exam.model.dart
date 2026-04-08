import 'package:cloud_firestore/cloud_firestore.dart';

class Exam {
  final String id;
  final String name;
  final String courseId;
  final Map<String, dynamic> questions;
  final int durationSeconds;

  // test
  Exam({
    required this.id,
    required this.name,
    required this.courseId,
    required this.questions,
    required this.durationSeconds,
  });

  factory Exam.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc, {String? courseId}) {
    final data = doc.data() ?? {};

    // Xử lý questions khi nó là Array trên Firestore
    Map<String, dynamic> rawQuestions = {};

    if (data['questions'] is List) {
      // Nếu là Array: ["id1", "id2"] -> chuyển thành Map để code InsideExamPage chạy tiếp được
      for (var id in data['questions']) {
        rawQuestions[id.toString()] = true;
      }
    } else if (data['questions'] is Map) {
      rawQuestions = Map<String, dynamic>.from(data['questions']);
    }

    final int duration =
        int.tryParse(data['durationMinutes']?.toString() ?? '0') ?? 0;

    return Exam(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      courseId: courseId ?? (data['courseId'] ?? '').toString(),
      questions: rawQuestions,
      durationSeconds: duration,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'courseId': courseId,
      'durationMinutes': durationSeconds,
      'questions': questions,
    };
  }
}
