import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';
import '../../../widget/smarttext.dart';
import '../../../logic/dictionary/domain/entities/dictionary_entity.dart';

enum AnswerStatus { unselected, selected, correct, wrong }

class AnswerOptionButton extends StatelessWidget {
  final String label;
  final String content;
  final AnswerStatus status;
  final VoidCallback onTap;
  final List<DictionaryEntity>? dictionary;
  final Function(DictionaryEntity)? onTermTap;

  const AnswerOptionButton({
    super.key,
    required this.label,
    required this.content,
    required this.onTap,
    this.status = AnswerStatus.unselected,
    this.dictionary,
    this.onTermTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color borderColor;
    Color labelBackgroundColor;
    Color labelTextColor;
    Color contentTextColor;

    switch (status) {
      case AnswerStatus.selected:
        backgroundColor = AppColor.examCorrectBg.withValues(alpha: 0.5); // Dùng màu xanh lơ nhạt
        borderColor = AppColor.buttonprimaryCol;
        labelBackgroundColor = AppColor.buttonprimaryCol;
        labelTextColor = Colors.white;
        contentTextColor = AppColor.examPrimaryNavy;
        break;
      case AnswerStatus.correct:
        backgroundColor = AppColor.examCorrectBg;
        borderColor = AppColor.examCorrectFill;
        labelBackgroundColor = AppColor.examCorrectFill;
        labelTextColor = Colors.white;
        contentTextColor = AppColor.reviewCorrectText;
        break;
      case AnswerStatus.wrong:
        backgroundColor = AppColor.examWrongBg;
        borderColor = AppColor.examWrongFill;
        labelBackgroundColor = AppColor.examWrongFill;
        labelTextColor = Colors.white;
        contentTextColor = AppColor.reviewIncorrectText;
        break;
      case AnswerStatus.unselected:
      default:
        backgroundColor = Colors.white;
        borderColor = AppColor.gray200;
        labelBackgroundColor = AppColor.gray200;
        labelTextColor = AppColor.examPrimaryNavy;
        contentTextColor = AppColor.textSecondary;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: labelBackgroundColor,
              ),
              child: Center(
                child: Text(
                  label,
                  style: AppTypography.heading4.copyWith(
                    fontSize: 15.sp,
                    color: labelTextColor,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: SmartText(
                text: content,
                dictionary: dictionary ?? const [],
                onTermTap: onTermTap ?? (term) {},
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                  color: contentTextColor,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
