import 'package:flutter/material.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_radius.dart';
import '../../../core/tokens/app_shadow.dart';
import '../../../core/tokens/app_spacing.dart';
import '../../../core/tokens/app_typography.dart';

class QuestionCard extends StatelessWidget {
  final int questionNumber;
  final String content;

  const QuestionCard({
    super.key,
    required this.questionNumber,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // maxHeight: 30vh tương đương khoảng 0.3 height của màn hình
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.3,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg), // 24px
      decoration: BoxDecoration(
        color: AppColor.cardBackground, // #FFFFFF
        borderRadius: BorderRadius.circular(AppRadius.lg), // 16px
        boxShadow: AppShadow.md, // Khớp với 0 4px 6px rgba(0,0,0,0.1)
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Label (Câu hỏi số X)
            Text(
              "Câu $questionNumber",
              style: AppTypography.heading.copyWith(
                fontSize: 20,
                color: AppColor.brandPrimary, // #202244
              ),
            ),
            const SizedBox(height: AppSpacing.sm), // 8px

            // Question Content
            Text(
              content,
              style: AppTypography.bodyLg.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.6,
                color: AppColor.brandPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}