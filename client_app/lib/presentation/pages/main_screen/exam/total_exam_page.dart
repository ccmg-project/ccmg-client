import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TotalExamPage extends StatefulWidget {
  final String courseId;
  final String examId;
  final String examName;
  final int totalQuestions;
  final int correctAnswers;
  final int durationMinutes;
  final int actualTimeSaved;
  final Map<String, String?> userAnswers;

  const TotalExamPage({
    super.key,
    required this.courseId,
    required this.examId,
    required this.examName,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationMinutes,
    required this.actualTimeSaved,
    required this.userAnswers,
  });

  @override
  State<TotalExamPage> createState() => _TotalExamPageState();
}

class _TotalExamPageState extends State<TotalExamPage> {
  final ExamController _examController = ExamController();

  @override
  void initState() {
    super.initState();
    _saveResults();
  }

  void _saveResults() async {
    try {
      await _examController.saveExamResult(
        examId: widget.examId,
        correctCount: widget.correctAnswers,
        totalQuestions: widget.totalQuestions,
        timeTakenSeconds: widget.actualTimeSaved,
        userAnswers: widget.userAnswers,
        maxDurationMinutes: widget.durationMinutes,
      );
    } catch (e) {
      print("Lỗi lưu kết quả: $e");
    }
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    double score = widget.totalQuestions > 0
        ? (widget.correctAnswers / widget.totalQuestions) * 10
        : 0;

    return Scaffold(
      backgroundColor: AppColor.appBackground, // Nền xám nhạt toàn trang
      appBar: AppBar(
        backgroundColor: Colors.transparent, // AppBar trong suốt như bản đầu
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Kết quả bài kiểm tra",
          style: TextStyle(
            color: AppColor.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 30.h),

                  // --- PHẦN TRÊN: Giữ như bản đầu (Thoáng, sạch sẽ) ---
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        height: 220.w,
                        width: 220.w,
                        child: CircularProgressIndicator(
                          value: score / 10,
                          strokeWidth: 12,
                          strokeCap: StrokeCap.round,
                          backgroundColor: AppColor.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColor.buttonprimaryCol,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            score.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 55.sp,
                              fontWeight: FontWeight.w900,
                              color: AppColor.textPrimary,
                            ),
                          ),
                          Text(
                            "/ 10",
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: AppColor.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 25.h),
                  Text(
                    score >= 8.0
                        ? "Tuyệt vời!"
                        : score >= 5.0
                        ? "Khá tốt!"
                        : "Cố gắng thêm nhé!",
                    style: TextStyle(
                      fontSize: 22.sp,
                      color: AppColor.primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 40.h),

                  // --- PHẦN DƯỚI: Giữ bản sau (Có Icon, phân khối rõ ràng) ---
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatBox(
                          "Đúng",
                          widget.correctAnswers.toString(),
                          AppColor.textCompleted,
                          Icons.check_circle_rounded,
                        ),
                        _buildStatBox(
                          "Sai",
                          (widget.totalQuestions - widget.correctAnswers)
                              .toString(),
                          AppColor.textNotStarted,
                          Icons.cancel_rounded,
                        ),
                        _buildStatBox(
                          "Thời gian",
                          _formatTime(
                            widget.actualTimeSaved > widget.durationMinutes
                                ? widget.durationMinutes
                                : widget.actualTimeSaved,
                          ),
                          AppColor.textPrimary,
                          Icons.timer_rounded,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),

          // Cụm Button cố định ở dưới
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
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewExamPage(
                        courseId: widget.courseId,
                        examId: widget.examId,
                        userAnswers: widget.userAnswers,
                        examName: widget.examName,
                      ),
                    ),
                  ),
                  Icons.assignment_turned_in_rounded,
                ),
                SizedBox(height: 12.h),
                _buildActionButton(
                  "LÀM LẠI BÀI THI",
                  AppColor.priAppbar,
                  AppColor.textDrawer,
                  () => Navigator.pop(context),
                  Icons.refresh_rounded,
                ),
              ],
            ),
          ),
        ],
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
            style: TextStyle(fontSize: 13.sp, color: AppColor.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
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
              style: TextStyle(
                color: txtColor,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
