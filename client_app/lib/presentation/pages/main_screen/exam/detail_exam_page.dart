import 'dart:convert';
import 'dart:math';

import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/exam/domain/entities/exam.entity.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import 'package:flutter/services.dart';


class DetailExamPage extends ConsumerStatefulWidget {
  final String examId;
  final String examName;

  const DetailExamPage({
    super.key,
    required this.examId,
    required this.examName,
  });

  @override
  ConsumerState<DetailExamPage> createState() => _DetailExamPageState();
}

class _DetailExamPageState extends ConsumerState<DetailExamPage> {
  int _limit = 2; // Mặc định hiển thị 2 bản ghi gần nhất

  // Hàm format thời gian chuẩn mm:ss
  String _formatTime(int totalSeconds) {
    if (totalSeconds <= 0) return "00:00";

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final hoursStr = hours.toString().padLeft(2, '0');
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hoursStr:$minutesStr:$secondsStr';
    } else {
      return '$minutesStr:$secondsStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    final examAsync = ref.watch(examByIdProvider(widget.examId));
    final historyAsync = ref.watch(examHistoryByExamProvider(widget.examId));

    return examAsync.when(
      data: (exam) => Scaffold(
        backgroundColor: AppColor.appBackground,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColor.textPrimary,
              size: 20,
            ),
            onPressed: () => AppNavigator.pop(context),
          ),
          title: Text(
            "Thông tin bài kiểm tra",
            style: AppTypography.heading4.copyWith(
              color: AppColor.textPrimary,
              fontSize: 18.sp,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- BANNER THÔNG TIN CHÍNH ---
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColor.surface,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FutureBuilder<List<dynamic>>(
                            future: rootBundle.loadString('assets/data/data.json').then((value) => json.decode(value)['banners']),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return Container(
                                  height: 160,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColor.gray100,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                );
                              }

                              final banners = snapshot.data!;
                              final randomBanner = banners[Random().nextInt(banners.length)];

                              return ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  randomBanner['imageUrl'],
                                  height: 160,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    height: 160,
                                    color: AppColor.priAppbar,
                                    child: const Icon(Icons.image, size: 50, color: AppColor.primary),
                                  ),
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      height: 160,
                                      color: AppColor.gray100,
                                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Text(
                            exam.name,
                            style: AppTypography.heading2.copyWith(
                              fontSize: 22.sp,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildInfoBadge(
                            Icons.timer_outlined,
                            "Thời gian: ${_formatTime(exam.durationSeconds)}",
                          ),
                          const SizedBox(height: 10),
                          _buildInfoBadge(
                            Icons.help_outline,
                            "Số lượng: ${exam.questions.length} câu hỏi",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // --- TIÊU ĐỀ LỊCH SỬ & FILTER ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Lịch sử làm bài",
                              style: AppTypography.heading4.copyWith(
                                fontSize: 18.sp,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => AppNavigator.pushNamed(
                                context,
                                RouteName.examHistory,
                                arguments: {
                                  'examId': widget.examId,
                                  'examName': exam.name,
                                },
                              ),
                              child: Text(
                                "(Xem tất cả)",
                                style: AppTypography.caption.copyWith(
                                  color: AppColor.primary,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColor.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColor.border),
                          ),
                          child: DropdownButton<int>(
                            value: _limit,
                            underline: const SizedBox(),
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 20,
                              color: AppColor.primary,
                            ),
                            items: [2, 5, 10].map((int value) {
                              return DropdownMenuItem<int>(
                                value: value,
                                child: Text(
                                  "Gần nhất $value",
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _limit = val!),
                          ),
                        ),
                      ],
                    ),

                    // --- DANH SÁCH LỊCH SỬ ---
                    historyAsync.when(
                      data: (historyList) {
                        if (historyList.isEmpty) return _buildEmptyHistory();
                        // Sắp xếp theo thời gian nộp bài mới nhất
                        final sortedHistory = [...historyList];
                        sortedHistory.sort((a, b) => b.submissionTime.compareTo(a.submissionTime));
                        final displayList = sortedHistory.take(_limit).toList();
                        
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(top: 10, bottom: 20),
                          itemCount: displayList.length,
                          itemBuilder: (context, index) {
                            final history = displayList[index];
                            return _buildHistoryCard(
                              context,
                              history,
                              historyList.length - index,
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      )),
                      error: (err, _) => Center(child: Text("Lỗi tải lịch sử: $err")),
                    ),
                  ],
                ),
              ),
            ),

            // --- NÚT BẮT ĐẦU ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => AppNavigator.pushNamed(
                    context,
                    RouteName.insideExam,
                    arguments: {
                      'examId': widget.examId,
                      'examName': exam.name,
                      'examDuration': exam.durationSeconds,
                      'numberOfQuestions': exam.questions.length,
                      'passScore': (exam.questions.length * 0.5).ceil(),
                    },
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.buttonPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "Bắt đầu làm bài",
                    style: AppTypography.buttonText.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColor.buttonPrimary),
        ),
      ),
      error: (err, _) => Scaffold(
        body: Center(
          child: Text(
            "Lỗi: $err",
            style: const TextStyle(color: AppColor.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.priAppbar.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColor.primary),
          const SizedBox(width: 12),
          Text(
            text,
            style: AppTypography.bodyMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColor.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    ExamHistory history,
    int attemptNumber,
  ) {
    final double percentage = history.totalQuestions > 0
        ? (history.correctCount / history.totalQuestions) * 100
        : 0;
    final bool isPassed = percentage >= 50;

    final Color statusBg = isPassed
        ? AppColor.statusCompleted
        : AppColor.statusNotStarted;
    final Color statusText = isPassed
        ? AppColor.textCompleted
        : AppColor.textNotStarted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: () => AppNavigator.pushNamed(
          context,
          RouteName.reviewExam,
          arguments: {
            'examResult': history,
            'examName': widget.examName,
            'examId': widget.examId,
          },
        ),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(color: statusBg, shape: BoxShape.circle),
          child: Icon(
            isPassed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: statusText,
            size: 30,
          ),
        ),
        title: Text(
          "Lần làm bài #$attemptNumber",
          style: AppTypography.heading4.copyWith(
            fontSize: 16.sp,
            color: AppColor.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  size: 14,
                  color: AppColor.textDisabled,
                ),
                const SizedBox(width: 4),
                Text(
                  "${history.submissionTime.day}/${history.submissionTime.month}/${history.submissionTime.year}",
                  style: AppTypography.caption.copyWith(color: AppColor.textSecondary),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.access_time_filled,
                  size: 14,
                  color: AppColor.textDisabled,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(history.timeTakenSeconds),
                  style: AppTypography.caption.copyWith(
                    color: AppColor.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${history.correctCount}/${history.totalQuestions}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: statusText,
                fontSize: 18,
              ),
            ),
            const Text(
              "Điểm số",
              style: TextStyle(fontSize: 10, color: AppColor.textDisabled),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Column(
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 50,
              color: AppColor.textDisabled.withOpacity(0.5),
            ),
            const SizedBox(height: 10),
            const Text(
              "Bạn chưa có lịch sử làm bài này.",
              style: AppTypography.bodyMd,
            ),
          ],
        ),
      ),
    );
  }
}
