import 'package:client_app/logic/exam/exam_legacy_controller.dart';
import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/logic/models/lesson.model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'domain/entities/course.entity.dart';
import 'data/models/course.model.dart';

class CourseController {
  final FirebaseFirestore _db;
  final ExamController _examCtrl;

  CourseController({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance,
      _examCtrl = ExamController(firestore: firestore); // Khởi tạo
  CollectionReference<Map<String, dynamic>> get _coursesCol =>
      _db.collection('courses');

  Future<List<Course>> getAllCourses() async {
    final snapshot = await _coursesCol
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs.map((doc) => CourseModel.fromJson({...doc.data(), 'id': doc.id})).toList();
  }

  Future<List<Topic>> getTopicsByCourse(String courseId) async {
    final topicsRef = _coursesCol.doc(courseId).collection('topics');

    final snapshot = await topicsRef
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => Topic.fromFirestore(doc, courseId: courseId))
        .toList();
  }

  Stream<List<Course>> watchAllCourses() {
    return _coursesCol
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (query) =>
              query.docs.map((doc) => CourseModel.fromJson({...doc.data(), 'id': doc.id})).toList(),
        );
  }

  Future<Topic?> getTopicDocument({
    required String courseId,
    required String topicId,
  }) async {
    try {
      final topicDocRef = _db
          .collection('courses')
          .doc(courseId)
          .collection('topics')
          .doc(topicId);
      final snapshot = await topicDocRef.get();

      if (!snapshot.exists) {
        return null;
      }
      return Topic.fromFirestore(snapshot); // Trả về toàn bộ Topic Model
    } catch (e) {
      debugPrint("Lỗi khi lấy Topic Document: $e");
      return null;
    }
  }

  // Phương thức MỚI: Lấy Khóa học có Exam
  Future<List<Course>> getCoursesWithExams() async {
    final allCourses = await getAllCourses();
    final List<Course> coursesWithExams = [];

    // Duyệt qua từng Course và kiểm tra xem có Exam nào không
    for (var course in allCourses) {
      final hasExams = await _examCtrl.hasExamsInCourse(course.id);
      if (hasExams) {
        coursesWithExams.add(course);
      }
    }

    return coursesWithExams;
  }

  Future<List<Map<String, dynamic>>> getCoursesWithFirstExamInfo() async {
    final allCourses = await getAllCourses();
    final List<Map<String, dynamic>> results = [];

    for (var course in allCourses) {
      final examName = await _examCtrl.getFirstExamName(course.id);
      results.add({
        'courseId': course.id,
        'courseName': course.name,
        'name': examName,
      });
    }

    return results;
  }

  // Lấy tất cả các bài học của một topic
  Future<List<Lesson>> getLessonsByTopic({
    required String courseId,
    required String topicId,
  }) async {
    try {
      // print('═══════════════════════════════════════════════════════');
      // print('🔍 DEBUG: Bắt đầu lấy lessons');
      // print('📁 Course ID: $courseId');
      // print('📁 Topic ID: $topicId');

      final lessonsRef = _coursesCol
          .doc(courseId)
          .collection('topics')
          .doc(topicId)
          .collection('lessons');

      // print('📍 Path đầy đủ: courses/$courseId/topics/$topicId/lessons');

      QuerySnapshot<Map<String, dynamic>> snapshot;

      // Query không orderBy trước để lấy tất cả documents (kể cả không có field order)
      // print('🔄 Query tất cả documents (không orderBy)...');
      snapshot = await lessonsRef.get();
      // print('✅ Query thành công - Lấy được ${snapshot.docs.length} documents');

      // Kiểm tra xem có documents nào có field 'order' không
      bool hasOrderField = false;
      if (snapshot.docs.isNotEmpty) {
        final firstDoc = snapshot.docs.first.data();
        hasOrderField =
            firstDoc.containsKey('order') && firstDoc['order'] != null;
        debugPrint('Documents có field "order": $hasOrderField');
        if (hasOrderField) {
          debugPrint(
            '   Giá trị order của document đầu tiên: ${firstDoc['order']}',
          );
        }
      }

      // print('📊 Số lượng documents từ Firestore: ${snapshot.docs.length}');

      final lessons = <Lesson>[];
      for (var doc in snapshot.docs) {
        try {
          // print('🔄 Đang parse document ${doc.id}...');
          final lesson = Lesson.fromFirestore(
            doc,
            topicId: topicId,
            courseId: courseId,
          );
          lessons.add(lesson);
          // print('✅ Parse thành công: ${lesson.name}');
        } catch (e) {
          debugPrint('Lỗi khi parse document ${doc.id}: $e');
          debugPrint('Data: ${doc.data()}');
        }
      }

      // Sắp xếp lại theo order nếu có, nếu không thì giữ nguyên thứ tự
      lessons.sort((a, b) => a.order.compareTo(b.order));
      return lessons;
    } catch (e) {
      rethrow;
    }
  }

  // Lấy chi tiết một bài học
  Future<Lesson?> getLessonById({
    required String courseId,
    required String topicId,
    required String lessonId,
  }) async {
    try {
      final lessonDocRef = _coursesCol
          .doc(courseId)
          .collection('topics')
          .doc(topicId)
          .collection('lessons')
          .doc(lessonId);
      final snapshot = await lessonDocRef.get();

      if (!snapshot.exists) {
        return null;
      }
      return Lesson.fromFirestore(
        snapshot,
        topicId: topicId, // Sử dụng topicId như chapterId trong model
        courseId: courseId,
      );
    } catch (e) {
      debugPrint("Lỗi khi lấy Lesson Document: $e");
      return null;
    }
  }
}
