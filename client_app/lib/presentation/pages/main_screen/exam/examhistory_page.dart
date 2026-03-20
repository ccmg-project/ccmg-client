import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/models/exam_history.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart';
import 'package:flutter/material.dart';

class ExamHistoryPage extends StatelessWidget {
  final String examId;
  final String examName;
  final String courseId;

  ExamHistoryPage({
    super.key,
    required this.examId,
    required this.examName,
    required this.courseId,
  });

  final ExamController _controller = ExamController();

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes phút $seconds giây';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        title: Text(
          'Lịch sử: $examName',
          style: const TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColor.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColor.textpriCol),
      ),
      body: StreamBuilder<List<ExamHistory>>(
        stream: _controller.getExamHistoryStream(examId: examId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColor.buttonprimaryCol,
              ),
            );
          }

          final historyList = snapshot.data ?? [];

          if (historyList.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có lịch sử làm bài',
                style: TextStyle(color: AppColor.textSecondCol),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: historyList.length,
            itemBuilder: (context, index) {
              final history = historyList[index];
              return _buildCard(context, history, index, historyList);
            },
          );
        },
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    ExamHistory history,
    int index,
    List<ExamHistory> list,
  ) {
    final percent = history.totalQuestions > 0
        ? (history.correctCount / history.totalQuestions)
        : 0;

    final isPassed = percent >= 0.5;

    final color = isPassed
        ? AppColor.buttonprimaryCol
        : AppColor.textSecondCol;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReviewExamPage(
                history: history,
                examName: examName,
                courseId: courseId,
                examId: examId,
                userAnswers: history.userAnswers,
              ),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Text(
            "${(percent * 100).round()}%",
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          "Lần #${list.length - index}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColor.textpriCol,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Đúng ${history.correctCount}/${history.totalQuestions}",
              style: const TextStyle(color: AppColor.textSecondCol),
            ),
            Text(
              _formatTime(history.timeTakenSeconds),
              style: const TextStyle(color: AppColor.textSecondCol),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios,
            size: 16, color: AppColor.textSecondCol),
      ),
    );
  }
}