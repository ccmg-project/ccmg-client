import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/course_remote_data_source.dart';
import '../data/datasources/course_local_data_source.dart';
import '../data/repositories/course_repository_impl.dart';
import '../domain/repositories/i_course_repository.dart';
import '../domain/entities/course.entity.dart';
import '../domain/usecases/get_all_courses_usecase.dart';
import '../domain/usecases/check_course_has_exams_usecase.dart';

final courseRemoteDataSourceProvider = Provider<CourseRemoteDataSource>((ref) {
  return CourseRemoteDataSource();
});

final courseLocalDataSourceProvider = Provider<CourseLocalDataSource>((ref) {
  return CourseLocalDataSource();
});

final courseRepositoryProvider = Provider<ICourseRepository>((ref) {
  final remoteDS = ref.watch(courseRemoteDataSourceProvider);
  final localDS = ref.watch(courseLocalDataSourceProvider);
  return CourseRepositoryImpl(remoteDS, localDS);
});

final getAllCoursesUseCaseProvider = Provider<GetAllCoursesUseCase>((ref) {
  return GetAllCoursesUseCase(ref.watch(courseRepositoryProvider));
});

final checkCourseHasExamsUseCaseProvider = Provider<CheckCourseHasExamsUseCase>((ref) {
  return CheckCourseHasExamsUseCase(ref.watch(courseRepositoryProvider));
});

final coursesProvider = FutureProvider<List<Course>>((ref) async {
  final useCase = ref.watch(getAllCoursesUseCaseProvider);
  return await useCase();
});

/// Lấy danh sách khóa học từ AutomationLand
final automationLandCoursesProvider = FutureProvider<List<Course>>((ref) async {
  final allCourses = await ref.watch(coursesProvider.future);
  return allCourses.where((c) => c.source == 'AutomationLand').toList();
});

final coursesWithExamsProvider = FutureProvider<List<Course>>((ref) async {
  final getAllUseCase = ref.watch(getAllCoursesUseCaseProvider);
  final checkUseCase = ref.watch(checkCourseHasExamsUseCaseProvider);
  
  final allCourses = await getAllUseCase();
  
  final List<Course> results = [];
  for (final course in allCourses) {
    final hasExams = await checkUseCase(course.id);
    if (hasExams) {
      results.add(course);
    }
  }
  return results;
});
