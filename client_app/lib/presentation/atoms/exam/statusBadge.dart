import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';

class StatusBadge extends StatelessWidget {
  final bool isCompleted;

  const StatusBadge({super.key, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final bg = isCompleted
        ? AppColor.statusCompletedBackground
        : AppColor.statusNotStartedBackground;

    final textColor = isCompleted
        ? AppColor.statusCompletedText
        : AppColor.statusNotStartedText;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isCompleted ? "Completed" : "Not Started",
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
