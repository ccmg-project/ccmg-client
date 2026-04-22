import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ExamHistoryPage extends ConsumerWidget {
  final String examId;
  final String examName;

  const ExamHistoryPage({
    super.key,
    required this.examId,
    required this.examName,
  });

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes phút $seconds giây';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(examHistoryByExamProvider(examId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => AppNavigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          'Lịch sử làm bài: $examName',
          style: AppTypography.heading4.copyWith(
            color: Colors.white,
            fontSize: 18.sp,
          ),
        ),
        backgroundColor: AppColor.buttonprimaryCol,
      ),
      body: historyAsync.when(
        data: (historyList) {
          if (historyList.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(30.w),
                child: Text(
                  'Bạn chưa làm bài thi này lần nào.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd,
                ),
              ),
            );
          }

          // Sắp xếp theo thời gian mới nhất
          final sortedHistory = [...historyList];
          sortedHistory.sort((a, b) => b.submissionTime.compareTo(a.submissionTime));

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16.0),
            itemCount: sortedHistory.length,
            itemBuilder: (context, index) {
              final history = sortedHistory[index];
              return _buildHistoryCard(context, history, index, sortedHistory);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Lỗi tải dữ liệu: $err')),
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
          AppNavigator.pushNamed(
            context,
            RouteName.reviewExam,
            arguments: {
              'examResult': history,
              'examName': examName,
              'examId': examId,
            },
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
                style: AppTypography.heading4.copyWith(
                  fontSize: 16.sp,
                  color: AppColor.textPrimary,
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
                  style: AppTypography.bodyMd,
                ),
                Text(
                  'Thời gian: ${_formatTime(history.timeTakenSeconds)}',
                  style: AppTypography.bodyMd,
                ),
                Text(
                  'Ngày làm: ${history.submissionTime.day}/${history.submissionTime.month}/${history.submissionTime.year}',
                  style: AppTypography.caption.copyWith(fontSize: 12.sp, color: AppColor.textSecondary),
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
