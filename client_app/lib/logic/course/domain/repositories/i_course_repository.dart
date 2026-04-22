import '../entities/course.entity.dart';

abstract class ICourseRepository {
  Future<List<Course>> getAllCourses();
  Future<bool> checkCourseHasExams(String courseId);
  Future<Course> getCourseById(String id);
}
