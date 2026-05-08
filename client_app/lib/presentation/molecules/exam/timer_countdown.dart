import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';

class TimerCountdown extends StatelessWidget {
  final int remainingSeconds;
  final Color? color;

  const TimerCountdown({
    super.key,
    required this.remainingSeconds,
    this.color,
  });

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer_outlined,
          color: color ?? AppColor.gray500,
          size: 20.sp,
        ),
        SizedBox(width: 4.w),
        Text(
          _formatTime(remainingSeconds),
          style: AppTypography.heading4.copyWith(
            color: color ?? AppColor.examPrimaryNavy,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
