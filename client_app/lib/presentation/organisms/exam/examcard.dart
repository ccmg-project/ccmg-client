import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/atoms/exam/examnumberbox.dart';
import 'package:client_app/presentation/atoms/exam/statusBadge.dart';
import 'package:client_app/presentation/molecules/exam_info.dart';
import 'package:flutter/material.dart';

class ExamCard extends StatelessWidget {
  final String title;
  final int index;
  final bool isCompleted;
  final VoidCallback onClick;
  final int questionCount;
  final int durationMinutes;

  const ExamCard({
    super.key,
    required this.title,
    required this.index,
    required this.isCompleted,
    required this.onClick,
    required this.questionCount,
    required this.durationMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColor.cardBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              color: Color.fromRGBO(0, 0, 0, 0.04),
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExamNumberBox(index: index),
            const SizedBox(width: 12),

            Expanded(
              child: ExamInfo(
                title: title,
                questionCount: questionCount,
                durationMinutes: durationMinutes,
              ),
            ),

            StatusBadge(isCompleted: isCompleted),
          ],
        ),
      ),
    );
  }
}
