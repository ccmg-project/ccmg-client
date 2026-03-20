import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  final String category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final isPro = category == "NANG_CAO";

    final bg = isPro
        ? AppColor.categoryProfessionalBackground
        : AppColor.categoryBasicBackground;

    final text = isPro
        ? AppColor.categoryProfessionalText
        : AppColor.categoryBasicText;

    final border = isPro
        ? AppColor.categoryProfessionalBorder
        : AppColor.categoryBasicBorder;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: text,
        ),
      ),
    );
  }
}
