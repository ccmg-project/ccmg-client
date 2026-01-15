import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/listquestion.model.dart';

class ListQuestionController {
  final FirebaseFirestore _db;

  ListQuestionController({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  // ===== Collection gốc =====
  CollectionReference<Map<String, dynamic>> get _coursesCol =>
      _db.collection('courses');

  CollectionReference<Map<String, dynamic>> _getListQuestionCol(
      String courseId) {
    return _coursesCol.doc(courseId).collection('listquestion');
  }

  Future<void> addQuestion({
    required String courseId,
    required ListQuestion question,
  }) async {
    try {
      await _getListQuestionCol(courseId).add(question.toJson());
    } catch (e) {
      print("Lỗi khi thêm câu hỏi: $e");
      rethrow;
    }
  }

  Future<bool> updateQuestion({
    required String courseId,
    required String questionId,
    required ListQuestion question,
  }) async {
    try {
      await _getListQuestionCol(courseId)
          .doc(questionId)
          .update(question.toJson());
      return true;
    } catch (e) {
      print("Lỗi khi cập nhật câu hỏi: $e");
      return false;
    }
  }

  Future<bool> deleteQuestion({
    required String courseId,
    required String questionId,
  }) async {
    try {
      await _getListQuestionCol(courseId).doc(questionId).delete();
      return true;
    } catch (e) {
      print("Lỗi khi xoá câu hỏi: $e");
      return false;
    }
  }

  Future<List<ListQuestion>> getAllQuestions(String courseId) async {
    try {
      final snapshot = await _getListQuestionCol(courseId).get();

      return snapshot.docs
          .map((doc) => ListQuestion.fromFirestore(doc))
          .toList();
    } catch (e) {
      print("Lỗi khi lấy danh sách câu hỏi: $e");
      return [];
    }
  }

  Future<ListQuestion?> getQuestionById({
    required String courseId,
    required String questionId,
  }) async {
    try {
      final doc = await _getListQuestionCol(courseId)
          .doc(questionId)
          .get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return ListQuestion.fromFirestore(doc);
    } catch (e) {
      print("Lỗi khi lấy câu hỏi: $e");
      return null;
    }
  }

  Future<List<ListQuestion>> getQuestionsByIds({
    required String courseId,
    required List<String> questionIds,
  }) async {
    try {
      if (questionIds.isEmpty) return [];

      // Firestore giới hạn 30 ID / whereIn
      final List<ListQuestion> result = [];

      for (int i = 0; i < questionIds.length; i += 30) {
        final chunk = questionIds.skip(i).take(30).toList();

        final snapshot = await _getListQuestionCol(courseId)
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        result.addAll(snapshot.docs
            .map((doc) => ListQuestion.fromFirestore(doc)));
      }

      return result;
    } catch (e) {
      print("Lỗi khi lấy danh sách câu hỏi theo ID: $e");
      return [];
    }
  }

  Future<bool> hasQuestions(String courseId) async {
    try {
      final snapshot =
      await _getListQuestionCol(courseId).limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print("Lỗi khi kiểm tra câu hỏi: $e");
      return false;
    }
  }

  Future<int> countQuestions(String courseId) async {
    try {
      final snapshot = await _getListQuestionCol(courseId).get();
      return snapshot.docs.length;
    } catch (e) {
      print("Lỗi khi đếm câu hỏi: $e");
      return 0;
    }
  }
}
