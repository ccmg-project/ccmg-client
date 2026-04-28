import '../../domain/repositories/i_course_repository.dart';
import '../datasources/course_remote_data_source.dart';
import '../../domain/entities/course.entity.dart';

class CourseRepositoryImpl implements ICourseRepository {
  final CourseRemoteDataSource _remoteDataSource;

  CourseRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Course>> getAllCourses() async {
    return await _remoteDataSource.getAllCourses();
  }

  @override
  Future<bool> checkCourseHasExams(String courseId) async {
    return await _remoteDataSource.checkCourseHasExams(courseId);
  }

  @override
  Future<Course> getCourseById(String id) async {
    return await _remoteDataSource.getCourseById(id);
  }
}
