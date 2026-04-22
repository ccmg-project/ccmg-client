class Exam {
  final String id;
  final String name;
  final String category;
  final Map<String, dynamic> questions;
  final int durationSeconds;

  Exam({
    required this.id,
    required this.name,
    required this.category,
    required this.questions,
    required this.durationSeconds,
  });
}
