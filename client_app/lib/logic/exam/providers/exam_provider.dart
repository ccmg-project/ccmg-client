import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/exam_remote_data_source.dart';
import '../data/repositories/exam_repository_impl.dart';
import '../domain/repositories/i_exam_repository.dart';
import '../domain/entities/exam.entity.dart';
import '../domain/entities/exam_history.entity.dart';
import '../domain/entities/listquestion.entity.dart';
import '../domain/usecases/get_exam_details_usecase.dart';
import '../domain/usecases/submit_exam_usecase.dart';
import '../domain/usecases/get_my_exam_history_usecase.dart';
import '../domain/usecases/get_questions_by_topic_usecase.dart';

final examRemoteDataSourceProvider = Provider<ExamRemoteDataSource>((ref) {
  return ExamRemoteDataSource();
});

final examRepositoryProvider = Provider<IExamRepository>((ref) {
  final dataSource = ref.watch(examRemoteDataSourceProvider);
  return ExamRepositoryImpl(dataSource);
});

// UseCase Providers

final getExamDetailsUseCaseProvider = Provider<GetExamDetailsUseCase>((ref) {
  return GetExamDetailsUseCase(ref.watch(examRepositoryProvider));
});

final getQuestionsByTopicUseCaseProvider = Provider<GetQuestionsByTopicUseCase>((ref) {
  return GetQuestionsByTopicUseCase(ref.watch(examRepositoryProvider));
});


final submitExamUseCaseProvider = Provider<SubmitExamUseCase>((ref) {
  return SubmitExamUseCase(ref.watch(examRepositoryProvider));
});

final getMyExamHistoryUseCaseProvider = Provider<GetMyExamHistoryUseCase>((ref) {
  return GetMyExamHistoryUseCase(ref.watch(examRepositoryProvider));
});

// Future Providers calling UseCases

final examByIdProvider = FutureProvider.family<Exam, String>((ref, examId) async {
  final useCase = ref.watch(getExamDetailsUseCaseProvider);
  return await useCase(examId);
});

final myExamHistoryProvider = FutureProvider<List<ExamHistory>>((ref) async {
  final useCase = ref.watch(getMyExamHistoryUseCaseProvider);
  return await useCase();
});

final examsByCategoryProvider = FutureProvider.family<List<Exam>, String>((ref, category) async {
  final repository = ref.watch(examRepositoryProvider);
  return await repository.getExamsByCategory(category);
});

final allExamsProvider = FutureProvider<List<Exam>>((ref) async {
  final repository = ref.watch(examRepositoryProvider);
  return await repository.getAllExams();
});

final questionsByCategoryProvider = FutureProvider.family<List<ListQuestion>, String>((ref, category) async {
  final repository = ref.watch(examRepositoryProvider);
  return await repository.getQuestionsByCategory(category);
});

final examHistoryByExamProvider = FutureProvider.family<List<ExamHistory>, String>((ref, examId) async {
  final repository = ref.watch(examRepositoryProvider);
  return await repository.getHistoryByExam(examId);
});


// Notifier for submitting exam
class ExamResultNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> submitExam({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
    required Map<String, String?> userAnswers,
    required List<String> questionOrder,
  }) async {
    final link = ref.keepAlive();
    state = const AsyncValue.loading();
    try {
      final useCase = ref.read(submitExamUseCaseProvider);
      await useCase(
        examId: examId,
        correctCount: correctCount,
        totalQuestions: totalQuestions,
        timeTakenSeconds: timeTakenSeconds,
        userAnswers: userAnswers,
        questionOrder: questionOrder,
      );
      if (ref.mounted) {
        state = const AsyncValue.data(null);
        // Invalidate history providers to force refresh UI
        ref.invalidate(myExamHistoryProvider);
        ref.invalidate(examHistoryByExamProvider(examId));
      }
    } catch (e, st) {
      if (ref.mounted) {
        state = AsyncValue.error(e, st);
      }
    } finally {
      link.close();
    }
  }
}

final examResultNotifierProvider = NotifierProvider.autoDispose<ExamResultNotifier, AsyncValue<void>>(ExamResultNotifier.new);
