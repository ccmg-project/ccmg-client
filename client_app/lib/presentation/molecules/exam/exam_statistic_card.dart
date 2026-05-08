import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';

class ExamStatisticCard extends StatelessWidget {
  final String title;
  final String value;

  const ExamStatisticCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: AppTypography.inputLabel.copyWith(
            color: AppColor.gray600,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          value,
          style: AppTypography.heading1.copyWith(
            fontSize: 32.sp,
            fontWeight: FontWeight.w900,
            color: AppColor.examPrimaryNavy,
          ),
        ),
      ],
    );
  }
}
