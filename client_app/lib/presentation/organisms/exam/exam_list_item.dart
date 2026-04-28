import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';

class ExamListItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
            // Khối hiển thị số (01, 02...)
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
            // Cột nội dung (Tên đề & Số lượng câu)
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
                    "$questionCount câu • $durationMinutes phút",
                    style: AppTypography.caption.copyWith(
                      fontSize: 13.sp,
                      color: AppColor.gray500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Khối các nhãn (Tag)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Nhãn Cơ Sở / Chuyên môn
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: tag == "CƠ SỞ" ? Colors.blue.shade50 : Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    tag,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: tag == "CƠ SỞ" ? Colors.blue.shade700 : Colors.purple.shade700,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Nhãn Đã làm / Chưa làm
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColor.gray400 : AppColor.gray600,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    isCompleted ? "Đã làm" : "Chưa làm",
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
