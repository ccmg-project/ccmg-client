import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';

class AppTypography {
  AppTypography._();

  static const bottomNavLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColor.bottomNavUnselectedLabel,
  );

  static const heading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColor.textPrimary,
  );

  static const bodyLg = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColor.textPrimary,
  );

  static const bodyMd = TextStyle(fontSize: 14);

  static const bodySm = TextStyle(fontSize: 12);

  static const caption = TextStyle(fontSize: 13, color: AppColor.textTertiary);
}
