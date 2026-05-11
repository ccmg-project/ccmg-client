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
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.3,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColor.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadow.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Câu $questionNumber",
              style: AppTypography.heading3.copyWith(
                fontSize: 20,
                color: AppColor.brandPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              content,
              style: AppTypography.bodyLg.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
