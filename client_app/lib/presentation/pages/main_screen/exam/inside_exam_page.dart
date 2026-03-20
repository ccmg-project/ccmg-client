import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/listquestion.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/total_exam_page.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/models/exam.model.dart';
import 'package:client_app/models/listquestion.model.dart' hide ListQuestion;
import 'dart:async';

class InsideExamPage extends StatefulWidget {
  final String courseId;
  final String examId;

  const InsideExamPage({
    super.key,
    required this.courseId,
    required this.examId,
  });

  @override
  State<InsideExamPage> createState() => _InsideExamPageState();
}

class _InsideExamPageState extends State<InsideExamPage> {
  final ExamController _examController = ExamController();

  int _currentQuestionIndex = 0;
  Map<String, String?> _userAnswers = {};

  List<ListQuestion> _questions = [];
  Exam? _examDetails;
  bool _isLoading = true;

  Timer? _timer;
  int _remainingSeconds = 0;
  late DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final exam = await _examController.getExamDetails(
        courseId: widget.courseId,
        examId: widget.examId,
      );

      if (exam == null || exam.questions.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      final ids = exam.questions.keys.toList();

      final questions = await _examController.getQuestionsByIds(
        courseId: widget.courseId,
        questionIds: ids,
      );

      if (!mounted) return;

      setState(() {
        _examDetails = exam;
        _questions = questions;
        _remainingSeconds = exam.durationSeconds;
        _isLoading = false;
      });

      _startTimer();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _submit();
      }
    });
  }

  void _submit() {
    int correct = 0;

    for (var q in _questions) {
      final ans = _userAnswers[q.id];
      if (ans != null && int.parse(ans) == q.correctIndex) {
        correct++;
      }
    }

    final secondsSpent = DateTime.now().difference(_startTime).inSeconds;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TotalExamPage(
          courseId: widget.courseId,
          examId: widget.examId,
          examName: _examDetails?.name ?? "",
          totalQuestions: _questions.length,
          correctAnswers: correct,
          durationMinutes: _examDetails?.durationSeconds ?? 0,
          userAnswers: _userAnswers.map((k, v) => MapEntry(k, v ?? "")), // ✅ FIX
          actualTimeSaved: secondsSpent,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _time(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return "$m:$sec";
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppColor.buttonprimaryCol,
          ),
        ),
      );
    }

    final q = _questions[_currentQuestionIndex];
    final selected = _userAnswers[q.id];

    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        backgroundColor: AppColor.buttonprimaryCol,
        title: Row(
          children: [
            IconButton(
              onPressed: () => showBackModalExam(context),
              icon: Image.asset(AppIcons.imgBack),
            ),
            const Spacer(),
            Text(_time(_remainingSeconds)),
            const Spacer(),
            Text("${_currentQuestionIndex + 1}/${_questions.length}"),
            const Spacer(),
            IconButton(
              onPressed: _submit,
              icon: const Icon(Icons.done),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(q.content),
                  ),
                  const SizedBox(height: 20),
                  ...List.generate(q.answers.length, (i) {
                    final isSelected = selected == i.toString();
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _userAnswers[q.id] =
                              isSelected ? null : i.toString();
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColor.buttonprimaryCol
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${String.fromCharCode(65 + i)}. ${q.answers[i]}",
                          style: TextStyle(
                            color:
                                isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _currentQuestionIndex > 0
                      ? () => setState(() => _currentQuestionIndex--)
                      : null,
                  icon: const Icon(Icons.arrow_back),
                ),
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.buttonprimaryCol,
                  ),
                  child: const Text("Nộp bài"),
                ),
                IconButton(
                  onPressed: _currentQuestionIndex < _questions.length - 1
                      ? () => setState(() => _currentQuestionIndex++)
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}