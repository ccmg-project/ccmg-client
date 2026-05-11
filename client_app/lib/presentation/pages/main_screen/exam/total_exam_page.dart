import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';

class TotalExamPage extends ConsumerStatefulWidget {
  final String examId;
  final String examName;
  final int totalQuestions;
  final int correctAnswers;
  final int durationMinutes;
  final int actualTimeSaved;
  final Map<String, String?> userAnswers;
  final List<String> questionOrder;

  const TotalExamPage({
    super.key,
    required this.examId,
    required this.examName,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationMinutes,
    required this.actualTimeSaved,
    required this.userAnswers,
    required this.questionOrder,
  });

  @override
  ConsumerState<TotalExamPage> createState() => _TotalExamPageState();
}

class _TotalExamPageState extends ConsumerState<TotalExamPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _saveResults());
  }

  void _saveResults() async {
    try {
      await ref.read(examResultNotifierProvider.notifier).submitExam(
        examId: widget.examId,
        correctCount: widget.correctAnswers,
        totalQuestions: widget.totalQuestions,
        timeTakenSeconds: widget.actualTimeSaved,
        userAnswers: widget.userAnswers,
        questionOrder: widget.questionOrder,
      );
    } catch (e) {
      debugPrint("Lỗi lưu kết quả: $e");
    }
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final double score = widget.totalQuestions > 0
        ? (widget.correctAnswers / widget.totalQuestions) * 100
        : 0;

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Kết quả bài kiểm tra",
          style: AppTypography.heading4.copyWith(
            color: AppColor.textPrimary,
            fontSize: 18.sp,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColor.textPrimary),
          onPressed: () => AppNavigator.popUntilFirst(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 30.h),
                  _buildScoreCircle(score),
                  SizedBox(height: 40.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 25.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatBox("Đúng", "${widget.correctAnswers}/${widget.totalQuestions}", AppColor.statusCompleted, Icons.check_circle_outline),
                        _buildStatBox("Sai", "${widget.totalQuestions - widget.correctAnswers}/${widget.totalQuestions}", AppColor.priexit, Icons.highlight_off),
                        _buildStatBox("Thời gian", _formatTime(widget.actualTimeSaved), AppColor.primary, Icons.timer_outlined),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(25.w, 20.h, 25.w, 40.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildActionButton(
                  "XEM LẠI BÀI LÀM",
                  AppColor.statusCompleted,
                  AppColor.textCompleted,
                  () {
                    final history = ExamHistory(
                      id: 'temp',
                      userId: 'temp',
                      examId: widget.examId,
                      submissionTime: DateTime.now(),
                      score: score.toInt(),
                      correctCount: widget.correctAnswers,
                      totalQuestions: widget.totalQuestions,
                      timeTakenSeconds: widget.actualTimeSaved,
                      userAnswers: widget.userAnswers,
                    );
                    AppNavigator.pushNamed(
                      context,
                      RouteName.reviewExam,
                      arguments: {
                        'examResult': history,
                        'examName': widget.examName,
                        'examId': widget.examId,
                      },
                    );
                  },
                  Icons.assignment_turned_in_rounded,
                ),
                SizedBox(height: 12.h),
                _buildActionButton(
                  "LÀM LẠI BÀI THI",
                  AppColor.priAppbar,
                  AppColor.textDrawer,
                  () => AppNavigator.pop(context),
                  Icons.refresh_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCircle(double score) {
    return Container(
      width: 180.w,
      height: 180.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "${score.toInt()}",
              style: AppTypography.heading1.copyWith(
                fontSize: 48.sp,
                color: AppColor.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              "Điểm của bạn",
              style: AppTypography.caption.copyWith(
                color: AppColor.textSecondary,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color, IconData icon) {
    return Container(
      width: 105.w,
      padding: EdgeInsets.symmetric(vertical: 18.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color.withOpacity(0.8), size: 26.sp),
          SizedBox(height: 8.h),
          Text(
            label,
            style: AppTypography.caption.copyWith(fontSize: 13.sp, color: AppColor.textSecondary),
          ),
          Text(
            value,
            style: AppTypography.heading4.copyWith(
              fontSize: 16.sp,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String title,
    Color bgColor,
    Color txtColor,
    VoidCallback onTap,
    IconData icon,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 56.h,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: txtColor, size: 22.sp),
            SizedBox(width: 10.w),
            Text(
              title,
              style: AppTypography.buttonText.copyWith(
                color: txtColor,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
