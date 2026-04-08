import 'package:cloud_firestore/cloud_firestore.dart';

class ListQuestion {
  final String id;
  final String content;
  final List<String> answers;
  final int correctIndex;
  final String? youtubeUrl;
  final String?   explanation;

  ListQuestion({
    required this.id,
    required this.content,
    required this.answers,
    required this.correctIndex,
    this.youtubeUrl,
    this.explanation,
  });

  /// Dùng khi tạo mới (chưa có id)
  factory ListQuestion.newQuestion({
    required String content,
    required List<String> answers,
    required int correctIndex,
  }) {
    return ListQuestion(
      id: '',
      content: content,
      answers: answers,
      correctIndex: correctIndex,
    );
  }

  /// Parse từ Firestore
  factory ListQuestion.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    // 1. Xử lý answers từ Map {A: "...", B: "..."} sang List ["àaf", "ăf", ...]
    List<String> parsedAnswers = [];
    if (data['answers'] is Map) {
      final Map<String, dynamic> mapAnswers = Map<String, dynamic>.from(data['answers']);
      // Lấy các giá trị theo thứ tự A, B, C, D
      parsedAnswers = [
        mapAnswers['A']?.toString() ?? '',
        mapAnswers['B']?.toString() ?? '',
        mapAnswers['C']?.toString() ?? '',
        mapAnswers['D']?.toString() ?? '',
      ].where((e) => e.isNotEmpty).toList(); // Loại bỏ nếu thiếu câu trả lời
    } else if (data['answers'] is List) {
      parsedAnswers = List<String>.from(data['answers'].map((e) => e.toString()));
    }

    // 2. Xử lý correctIndex từ String "2" sang int 2
    int index = 0;
    var rawIndex = data['correctIndex'];
    if (rawIndex is String) {
      index = int.tryParse(rawIndex) ?? 0;
    } else if (rawIndex is num) {
      index = rawIndex.toInt();
    }

    return ListQuestion(
      id: doc.id,
      content: (data['content'] ?? '').toString(),
      answers: parsedAnswers,
      correctIndex: index,
      youtubeUrl: data['youtubeUrl']?.toString(),
      explanation: data['explanation']?.toString(),
    );
  }

  /// Convert để lưu Firestore
  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'answers': answers,
      'correctIndex': correctIndex,
      'youtubeUrl': youtubeUrl,   // Lưu lên Firebase
      'explanation': explanation,
    };
  }

  /// Copy khi cần edit
  ListQuestion copyWith({
    String? id,
    String? content,
    List<String>? answers,
    int? correctIndex,
    String? youtubeUrl,
    String? explanation,
  }) {
    return ListQuestion(
      id: id ?? this.id,
      content: content ?? this.content,
      answers: answers ?? this.answers,
      correctIndex: correctIndex ?? this.correctIndex,
      youtubeUrl: youtubeUrl ?? this.youtubeUrl,
      explanation: explanation ?? this.explanation,
    );
  }
}
