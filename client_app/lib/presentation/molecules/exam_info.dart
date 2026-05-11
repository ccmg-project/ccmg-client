import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';

class ExamInfo extends StatelessWidget {
  final String title;
  final int questionCount;
  final int durationMinutes;

  const ExamInfo({
    super.key,
    required this.title,
    required this.questionCount,
    required this.durationMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "$questionCount câu • $durationMinutes phút",
          style: const TextStyle(fontSize: 13, color: AppColor.textSecondary),
        ),
      ],
    );
  }
}
