import '../repositories/i_course_repository.dart';

class CheckCourseHasExamsUseCase {
  final ICourseRepository repository;

  CheckCourseHasExamsUseCase(this.repository);

  Future<bool> call(String courseId) async {
    return await repository.checkCourseHasExams(courseId);
  }
}
