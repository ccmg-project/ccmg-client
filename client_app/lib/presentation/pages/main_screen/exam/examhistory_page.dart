import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart'; // Đảm bảo import đúng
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
      appBar: AppBar(
        title: Text(
          'Lịch sử làm bài: $examName',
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
            return Center(child: Text('Lỗi tải dữ liệu: ${snapshot.error}'));
          }

          final historyList = snapshot.data ?? [];

          if (historyList.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(30.0),
                child: Text(
                  'Bạn chưa làm bài thi này lần nào.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16.0),
            itemCount: historyList.length,
            itemBuilder: (context, index) {
              final history = historyList[index];
              return _buildHistoryCard(context, history, index, historyList);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    ExamHistory history,
    int index,
    List<ExamHistory> historyList,
  ) {
    final double percentage = history.totalQuestions > 0
        ? (history.correctCount / history.totalQuestions) * 100
        : 0;
    final bool isPassed = percentage >= 50;
    final Color scoreColor = isPassed
        ? Colors.green.shade700
        : Colors.red.shade700;
    final String statusText = isPassed ? 'Hoàn thành' : 'Chưa đạt';

    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        // Bọc InkWell ở đây để toàn bộ Card có thể nhấn được
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          // 🔥 Chuyển đến trang ReviewExamPage
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReviewExamPage(
                history: history,
                examName: examName,
                courseId: courseId,
                examId: examId,
                userAnswers: history.userAnswers,
              ),
            ),
          );
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 16,
          ),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: scoreColor,
            child: Text(
              '${percentage.round()}%',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lần làm bài #${historyList.length - index}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              _buildStatusBadge(statusText, scoreColor),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đúng: ${history.correctCount}/${history.totalQuestions} câu',
                ),
                Text('Thời gian: ${_formatTime(history.timeTakenSeconds)}'),
                Text(
                  'Ngày làm: ${history.submissionTime.day}/${history.submissionTime.month}/${history.submissionTime.year}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
