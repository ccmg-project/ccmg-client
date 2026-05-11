import 'package:flutter/material.dart';
import '../../core/tokens/app_color.dart';
import '../../core/tokens/app_radius.dart';
import '../../core/tokens/app_shadow.dart';
import '../../core/tokens/app_spacing.dart';

class AnswerOption extends StatelessWidget {
  final String label; // A, B, C, D
  final String text;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isFinished;

  const AnswerOption({
    super.key,
    required this.label,
    required this.text,
    this.isSelected = false,
    required this.onTap,
    this.isFinished = false,
  });

  @override
  Widget build(BuildContext context) {
    // Logic xác định màu sắc dựa trên trạng thái Selected
    final bgColor = isSelected
        ? AppColor.answerSelectedBackground
        : AppColor.answerUnselectedBackground;

    final borderColor = isSelected
        ? AppColor.answerSelectedBorder
        : AppColor.answerUnselectedBorder;

    return GestureDetector(
      onTap: isFinished ? null : onTap, // Khóa click nếu đã nộp bài
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md), // 12-16px
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: AppShadow.sm,
        ),
        child: Row(
          children: [
            // Option Circle (A/B/C/D)
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColor.answerSelectedCircle
                    : AppColor.answerUnselectedCircle,
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColor.brandPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Option Text
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  color: isSelected ? AppColor.answerSelectedText : AppColor.brandPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
