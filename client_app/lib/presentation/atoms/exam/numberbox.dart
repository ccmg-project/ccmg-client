import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';

class ExamNumberBox extends StatelessWidget {
  final int index;

  const ExamNumberBox({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColor.cardNumberBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        "${index + 1}",
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColor.cardNumberText,
        ),
      ),
    );
  }
}
