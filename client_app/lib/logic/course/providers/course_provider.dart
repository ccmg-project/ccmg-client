import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/course_remote_data_source.dart';
import '../data/repositories/course_repository_impl.dart';
import '../domain/repositories/i_course_repository.dart';
import '../domain/entities/course.entity.dart';
import '../domain/usecases/get_all_courses_usecase.dart';
import '../domain/usecases/check_course_has_exams_usecase.dart';

final courseRemoteDataSourceProvider = Provider<CourseRemoteDataSource>((ref) {
  return CourseRemoteDataSource();
});

final courseRepositoryProvider = Provider<ICourseRepository>((ref) {
  final dataSource = ref.watch(courseRemoteDataSourceProvider);
  return CourseRepositoryImpl(dataSource);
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
