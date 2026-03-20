import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:flutter/material.dart';

class ExamInfo extends StatelessWidget {
  final Exam exam;

  const ExamInfo({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exam.name,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColor.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "${exam.questions.length} câu • ${exam.durationSeconds ~/ 60} phút",
          style: const TextStyle(fontSize: 13, color: AppColor.textSecondary),
        ),
      ],
    );
  }
}
