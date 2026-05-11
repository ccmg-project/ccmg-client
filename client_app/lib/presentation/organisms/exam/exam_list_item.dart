import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';
import '../../../core/localization/app_translation.dart';

class ExamListItem extends ConsumerWidget {
  final String title;
  final int index;
  final int questionCount;
  final int durationMinutes;
  final bool isCompleted;
  final String tag;
  final VoidCallback onTap;

  const ExamListItem({
    super.key,
    required this.title,
    required this.index,
    required this.questionCount,
    required this.durationMinutes,
    required this.isCompleted,
    required this.tag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Logic color dựa trên nội dung dịch thuật hoặc logic ban đầu
    // Để an toàn và clean code, ta nên check theo key dịch thuật hoặc pass một enum thay vì string
    final bool isBasic = tag == "basic".tr(ref).toUpperCase() || tag == "CƠ SỞ";

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: AppColor.gray200.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: AppColor.gray100,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Center(
                child: Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: AppTypography.heading3.copyWith(
                    fontSize: 20.sp,
                    color: AppColor.gray600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.heading4.copyWith(
                      fontSize: 16.sp,
                      color: AppColor.examPrimaryNavy,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "$questionCount ${"questions_unit".tr(ref)} • $durationMinutes ${"minutes_unit".tr(ref)}",
                    style: AppTypography.caption.copyWith(
                      fontSize: 13.sp,
                      color: AppColor.gray500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: isBasic ? Colors.blue.shade50 : Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    tag,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: isBasic ? Colors.blue.shade700 : Colors.purple.shade700,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColor.gray400 : AppColor.gray600,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    isCompleted ? "done".tr(ref) : "not_done".tr(ref),
                    style: AppTypography.caption.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
