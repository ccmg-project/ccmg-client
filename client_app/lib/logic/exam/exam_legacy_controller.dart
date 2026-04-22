import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'domain/entities/exam.entity.dart';
import 'domain/entities/exam_history.entity.dart';
import 'domain/entities/listquestion.entity.dart';
import 'data/models/exam.model.dart';
import 'data/models/exam_history.model.dart';
import 'data/models/listquestion.model.dart';

class ExamController {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  ExamController({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _coursesCol =>
      _db.collection('courses');

  CollectionReference<Map<String, dynamic>> _getQuestionsCollection(
    String courseId,
  ) {
    return _db.collection('courses').doc(courseId).collection('listquestion');
  }

  CollectionReference<Map<String, dynamic>> get _historyCol =>
      _db.collection('exam_history');

  CollectionReference<Map<String, dynamic>> _getExamsCol(String courseId) {
    return _coursesCol.doc(courseId).collection('exams');
  }

  //Exam
  Future<List<Exam>> getExamsByCourse(String courseId) async {
    try {
      final snapshot = await _getExamsCol(courseId).get();
      return snapshot.docs.map((d) => ExamModel.fromJson({...d.data(), 'id': d.id})).toList();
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
      return ExamModel.fromJson({...doc.data()!, 'id': doc.id});
    } catch (e) {
      print('❌ getExamDetails error: $e');
      return null;
    }
  }

  Future<Map<String, Exam>> getAllExamsMap() async {
    try {
      final map = <String, Exam>{};
      final coursesSnap = await _coursesCol.get();
      for (var courseDoc in coursesSnap.docs) {
        final examsSnap = await courseDoc.reference.collection('exams').get();
        for (var examDoc in examsSnap.docs) {
          try {
            map[examDoc.id] = ExamModel.fromJson({...examDoc.data(), 'id': examDoc.id});
          } catch (e) {
            // Skip malformed exams
          }
        }
      }
      return map;
    } catch (e) {
      print('❌ getAllExamsMap error: $e');
      return {};
    }
  }

  // Question
  /// 🔥 Load full Question từ list ID
  Future<List<ListQuestion>> getQuestionsByIds({
    required String courseId,
    required List<String> questionIds,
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
            results.add(ListQuestionModel.fromJson({...doc.data()!, 'id': doc.id}));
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

  // Exam History
  // Trong ExamController
  Future<void> saveExamResult({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
    required int maxDurationMinutes, // Lấy từ Exam model truyền qua
    required Map<String, String?> userAnswers,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw Exception('User not logged in');

    // Logic chặn: Nếu làm lố (601, 602...) thì chỉ lấy đúng maxSeconds (600)
    final int actualTimeSaved = timeTakenSeconds > maxDurationMinutes
        ? maxDurationMinutes
        : timeTakenSeconds;

    final score = ((correctCount / totalQuestions) * 100).round();

    final data = {
      'userId': uid,
      'examId': examId,
      'score': score,
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'timeTakenSeconds': actualTimeSaved, // Lưu con số đã được ép trần
      'submissionTime': FieldValue.serverTimestamp(),
      'userAnswers': userAnswers,
    };

    await _historyCol.add(data);
  }

  Stream<List<ExamHistory>> getAllExamHistoryStream() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();

    return _historyCol
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => ExamHistoryModel.fromJson({...d.data(), 'id': d.id}))
              .toList(),
        );
  }

  Stream<List<ExamHistory>> getExamHistoryStream({required String examId}) {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();

    return _historyCol
        .where('userId', isEqualTo: uid)
        .where('examId', isEqualTo: examId)
        .orderBy('submissionTime', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => ExamHistoryModel.fromJson({...d.data(), 'id': d.id}))
              .toList(),
        );
  }
}
