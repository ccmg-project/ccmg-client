import '../../domain/repositories/i_exam_repository.dart';
import '../datasources/exam_remote_data_source.dart';
import '../../domain/entities/exam.entity.dart';
import '../../domain/entities/listquestion.entity.dart';
import '../../domain/entities/exam_history.entity.dart';

class ExamRepositoryImpl implements IExamRepository {
  final ExamRemoteDataSource _remoteDataSource;

  ExamRepositoryImpl(this._remoteDataSource);


  @override
  Future<List<Exam>> getExamsByCategory(String category) async {
    return await _remoteDataSource.getExamsByCategory(category);
  }

  @override
  Future<List<Exam>> getAllExams() async {
    return await _remoteDataSource.getAllExams();
  }

  @override
  Future<Exam> getExamDetails(String examId) async {
    return await _remoteDataSource.getExamDetails(examId);
  }


  @override
  Future<List<ListQuestion>> getQuestionsByCategory(String category) async {
    return await _remoteDataSource.getQuestionsByCategory(category);
  }

  @override
  Future<List<ListQuestion>> getQuestionsByTopic(String topicNumber, {int limit = 20}) async {
    return await _remoteDataSource.getQuestionsByTopic(topicNumber, limit: limit);
  }

  @override
  Future<ListQuestion> getQuestionById(String questionId) async {
    return await _remoteDataSource.getQuestionById(questionId);
  }

  @override
  Future<void> submitExam({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
    required Map<String, String?> userAnswers,
    required List<String> questionOrder,
  }) async {
    final List<Map<String, dynamic>> answersList = [];

    userAnswers.forEach((qId, chosen) {
      if (chosen != null) {
        final int? index = int.tryParse(chosen);
        if (index != null) {
          final String label = String.fromCharCode(65 + index); // 0 -> A, 1 -> B...
          answersList.add({
            'questionId': qId,
            'chosenOption': label,
          });
        }
      }
    });

    final data = {
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'timeTakenSeconds': timeTakenSeconds,
      'userAnswers': answersList,
      'questionOrder': questionOrder,
      'submittedAt': DateTime.now().toIso8601String(),
    };
    await _remoteDataSource.submitExam(examId, data);
  }

  @override
  Future<List<ExamHistory>> getMyHistory() async {
    return await _remoteDataSource.getMyHistory();
  }

  @override
  Future<List<ExamHistory>> getHistoryByExam(String examId) async {
    return await _remoteDataSource.getHistoryByExam(examId);
  }

  @override
  Future<void> bookmarkQuestion(String questionId) async {
    await _remoteDataSource.bookmarkQuestion(questionId);
  }

  @override
  Future<void> unbookmarkQuestion(String questionId) async {
    await _remoteDataSource.unbookmarkQuestion(questionId);
  }

  @override
  Future<List<ListQuestion>> getBookmarkedQuestions() async {
    return await _remoteDataSource.getBookmarkedQuestions();
  }
}
