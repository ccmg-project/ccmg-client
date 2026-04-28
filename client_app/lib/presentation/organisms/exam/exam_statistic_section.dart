import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../molecules/exam/exam_statistic_card.dart';
import '../../../core/tokens/app_color.dart';

class ExamStatisticSection extends StatelessWidget {
  final int totalExams;
  final int completedExams;

  const ExamStatisticSection({
    super.key,
    required this.totalExams,
    required this.completedExams,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.symmetric(vertical: 24.h),
      decoration: BoxDecoration(
        color: const Color(0xFFD6E4ED), // Màu nền thống kê
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: ExamStatisticCard(
              title: "Tổng số đề",
              value: totalExams.toString(),
            ),
          ),
          Container(
            width: 1,
            height: 40.h,
            color: AppColor.gray400,
          ), // Đường kẻ dọc chia cách
          Expanded(
            child: ExamStatisticCard(
              title: "Đã hoàn thành",
              value: completedExams.toString(),
            ),
          ),
        ],
      ),
    );
  }
}
