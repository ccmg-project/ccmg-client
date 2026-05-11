class ExamHistory {
  final String id;
  final String userId;
  final String examId;
  final DateTime submissionTime;
  final int score;
  final int correctCount;
  final int totalQuestions;
  final int timeTakenSeconds;
  final Map<String, String?> userAnswers;

  ExamHistory({
    required this.id,
    required this.userId,
    required this.examId,
    required this.submissionTime,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.timeTakenSeconds,
    required this.userAnswers,
  });
}
