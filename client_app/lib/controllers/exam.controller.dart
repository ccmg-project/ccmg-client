import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/exam.model.dart';
import '../models/exam_history.model.dart';
import '../models/listquestion.model.dart';

class ExamController {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  ExamController({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // ===== AUTH =====
  String? get currentUserId => _auth.currentUser?.uid;

  // ===== COLLECTIONS =====
  CollectionReference<Map<String, dynamic>> get _coursesCol =>
      _db.collection('courses');

  CollectionReference<Map<String, dynamic>> _getQuestionsCollection(String courseId) {
    return _db.collection('courses').doc(courseId).collection('listquestion');
  }

  CollectionReference<Map<String, dynamic>> get _historyCol =>
      _db.collection('exam_history');

  CollectionReference<Map<String, dynamic>> _getExamsCol(String courseId) {
    return _coursesCol.doc(courseId).collection('exams');
  }

  // ============================================================
  // ======================== EXAM ===============================
  // ============================================================

  Future<List<Exam>> getExamsByCourse(String courseId) async {
    try {
      final snapshot = await _getExamsCol(courseId).get();
      return snapshot.docs.map((d) => Exam.fromFirestore(d)).toList();
    } catch (e) {
      print('❌ getExamsByCourse error: $e');
      return [];
    }
  }

  Future<bool> hasExamsInCourse(String courseId) async {
    try {
      final snapshot = await _getExamsCol(courseId).limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ hasExamsInCourse error: $e');
      return false;
    }
  }

  Future<String?> getFirstExamName(String courseId) async {
    try {
      final snapshot = await _getExamsCol(courseId).limit(1).get();
      if (snapshot.docs.isEmpty) return null;
      return snapshot.docs.first.data()['name'] as String?;
    } catch (e) {
      print('❌ getFirstExamName error: $e');
      return null;
    }
  }

  Future<List<String>> getAllExamNames(String courseId) async {
    try {
      final snapshot = await _getExamsCol(courseId).get();
      return snapshot.docs
          .map((d) => d.data()['name'])
          .whereType<String>()
          .toList();
    } catch (e) {
      print('❌ getAllExamNames error: $e');
      return [];
    }
  }

  Future<Exam?> getExamDetails({
    required String courseId,
    required String examId,
  }) async {
    try {
      final doc = await _getExamsCol(courseId).doc(examId).get();
      if (!doc.exists || doc.data() == null) return null;
      return Exam.fromFirestore(doc);
    } catch (e) {
      print('❌ getExamDetails error: $e');
      return null;
    }
  }

  // ============================================================
  // ===================== QUESTIONS ============================
  // ============================================================

  /// 🔥 Load full Question từ list ID
  Future<List<ListQuestion>> getQuestionsByIds({
    required String courseId,
    required List<String> questionIds
  }) async {
    if (questionIds.isEmpty) return [];

    try {
      final List<Future<DocumentSnapshot<Map<String, dynamic>>>> futures = [];

      // Sử dụng for-in để đảm bảo tính Iterable
      for (String id in questionIds) {
        futures.add(_getQuestionsCollection(courseId).doc(id).get());
      }

      final snapshots = await Future.wait(futures);

      final List<ListQuestion> results = [];
      for (var doc in snapshots) {
        if (doc.exists && doc.data() != null) {
          try {
            results.add(ListQuestion.fromFirestore(doc));
          } catch (parseError) {
            print("❌ Lỗi parse câu hỏi ID ${doc.id}: $parseError");
          }
        }
      }

      return results;
    } catch (e) {
      print('❌ getQuestionsByIds error: $e');
      return [];
    }
  }

  // ============================================================
  // ===================== EXAM HISTORY =========================
  // ============================================================

  Future<void> saveExamResult({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
  }) async {
    final uid = currentUserId;
    if (uid == null) {
      throw Exception('User not logged in');
    }

    final score =
    ((correctCount / totalQuestions) * 100).round(); // %

    final data = {
      'userId': uid,
      'examId': examId,
      'score': score,
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'timeTakenSeconds': timeTakenSeconds,
      'submissionTime': FieldValue.serverTimestamp(),
    };

    await _historyCol.add(data);
  }

  Stream<List<ExamHistory>> getExamHistoryStream({
    required String examId,
  }) {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();

    return _historyCol
        .where('userId', isEqualTo: uid)
        .where('examId', isEqualTo: examId)
        .orderBy('submissionTime', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
          .map((d) => ExamHistory.fromMap(d.id, d.data()))
          .toList(),
    );
  }
}
