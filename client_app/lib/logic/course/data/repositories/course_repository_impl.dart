import '../../domain/repositories/i_course_repository.dart';
import '../datasources/course_remote_data_source.dart';
import '../datasources/course_local_data_source.dart';
import '../../domain/entities/course.entity.dart';

class CourseRepositoryImpl implements ICourseRepository {
  final CourseRemoteDataSource _remoteDataSource;
  final CourseLocalDataSource _localDataSource;

  CourseRepositoryImpl(this._remoteDataSource, this._localDataSource);

  @override
  Future<List<Course>> getAllCourses() async {
    // Tạm thời lấy dữ liệu từ JSON assets cho đến khi API BE có dữ liệu
    return await _localDataSource.getCoursesFromAssets();
    // Khi API sẵn sàng, chỉ cần đổi thành: return await _remoteDataSource.getAllCourses();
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
