import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/models/exam_history.model.dart';
import 'package:flutter/material.dart';

class ExamHistoryPage extends StatelessWidget {
  final String examId;
  final String examName;

  ExamHistoryPage({super.key, required this.examId, required this.examName});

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
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColor.buttonprimaryCol,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<List<ExamHistory>>(
        stream: _controller.getExamHistoryStream(examId: examId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(
              child: Text("Chưa có lịch sử làm bài"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final h = list[index];
              return _card(context, h, index, list.length);
            },
          );
        },
      ),
    );
  }

  Widget _card(
    BuildContext context,
    ExamHistory h,
    int index,
    int total,
  ) {
    final percent = h.totalQuestions > 0
        ? (h.correctCount / h.totalQuestions) * 100
        : 0;

    final passed = percent >= 50;

    final color = passed ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(
            '${percent.round()}%',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          'Lần #${total - index}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Đúng: ${h.correctCount}/${h.totalQuestions}'),
            Text('Thời gian: ${_formatTime(h.timeTakenSeconds)}'),
            Text(
              '${h.submissionTime.day}/${h.submissionTime.month}/${h.submissionTime.year}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), // ✅ FIX
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            passed ? "Đạt" : "Chưa đạt",
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}