import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/providers/exam_history.dart';
import 'package:client_app/presentation/atoms/exam/categoryBadge.dart';
import 'package:client_app/presentation/atoms/exam/examnumberbox.dart';
import 'package:client_app/presentation/atoms/exam/statusBadge.dart';
import 'package:client_app/presentation/molecules/exam_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExamCard extends ConsumerWidget {
  final Exam exam;
  final int index;
  final VoidCallback onClick;

  const ExamCard({
    super.key,
    required this.exam,
    required this.index,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final histories = ref.watch(examHistoryProvider);

    final isCompleted = histories.any((h) => h.examId == exam.id);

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
        child: Stack(
          children: [
            Row(
              children: [
                ExamNumberBox(index: index),
                const SizedBox(width: 12),

                Expanded(child: ExamInfo(exam: exam)),

                StatusBadge(isCompleted: isCompleted),
              ],
            ),

            // Positioned(
            //   top: 0,
            //   right: 0,
            //   child: CategoryBadge(category: category),
            // ),
          ],
        ),
      ),
    );
  }
}
