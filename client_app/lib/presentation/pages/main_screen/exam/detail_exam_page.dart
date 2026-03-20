import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart';
import 'package:client_app/presentation/pages/main_screen/exam/inside_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/models/exam.model.dart';
import 'package:client_app/models/exam_history.model.dart';

class DetailExamPage extends StatefulWidget {
  final String examId;
  final String courseId;
  final String examName;

  const DetailExamPage({
    super.key,
    required this.examId,
    required this.examName,
    required this.courseId,
  });

  @override
  State<DetailExamPage> createState() => _DetailExamPageState();
}

class _DetailExamPageState extends State<DetailExamPage> {
  final ExamController _examController = ExamController();
  late Future<Exam?> _examDetailsFuture;

  int _limit = 2;

  @override
  void initState() {
    super.initState();
    _examDetailsFuture = _examController.getExamDetails(
      courseId: widget.courseId,
      examId: widget.examId,
    );
  }

  String _formatTime(int totalSeconds) {
    if (totalSeconds <= 0) return "00:00";

    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Exam?>(
      future: _examDetailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColor.buttonprimaryCol,
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text("Lỗi tải dữ liệu")),
          );
        }

        final exam = snapshot.data!;

        return Scaffold(
          backgroundColor: AppColor.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back,
                  color: AppColor.textpriCol),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Thông tin bài kiểm tra",
              style: TextStyle(
                color: AppColor.textpriCol,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      /// CARD INFO
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Text(
                              exam.name,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColor.textpriCol,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${exam.questions.length} câu • ${_formatTime(exam.durationSeconds)}",
                              style: const TextStyle(
                                color: AppColor.textSecondCol,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// HISTORY
                      StreamBuilder<List<ExamHistory>>(
                        stream: _examController.getExamHistoryStream(
                          examId: widget.examId,
                        ),
                        builder: (context, snapshot) {
                          final list = snapshot.data ?? [];

                          if (list.isEmpty) {
                            return const Text("Chưa có lịch sử");
                          }

                          return Column(
                            children: list.take(_limit).map((h) {
                              final percent = h.totalQuestions > 0
                                  ? (h.correctCount / h.totalQuestions)
                                  : 0;

                              final done = percent >= 0.5;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColor.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  title: Text(
                                    "${h.correctCount}/${h.totalQuestions}",
                                  ),
                                  subtitle: Text(
                                    _formatTime(h.timeTakenSeconds),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: done
                                          ? AppColor.buttonprimaryCol
                                              .withOpacity(0.1)
                                          : AppColor.border,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      done ? "Đạt" : "Chưa đạt",
                                      style: TextStyle(
                                        color: done
                                            ? AppColor.buttonprimaryCol
                                            : AppColor.textSecondCol,
                                      ),
                                    ),
                                  ),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReviewExamPage(
                                        history: h,
                                        examName: widget.examName,
                                        courseId: widget.courseId,
                                        examId: widget.examId,
                                        userAnswers: h.userAnswers,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              /// BUTTON
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InsideExamPage(
                        courseId: widget.courseId,
                        examId: widget.examId,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.buttonprimaryCol,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text("Bắt đầu làm bài"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}