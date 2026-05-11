import '../entities/course.entity.dart';
import '../repositories/i_course_repository.dart';

class GetAllCoursesUseCase {
  final ICourseRepository repository;

  GetAllCoursesUseCase(this.repository);

  Future<List<Course>> call() async {
    return await repository.getAllCourses();
  }
}
