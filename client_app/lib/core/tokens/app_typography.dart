import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';

class AppTypography {
  AppTypography._();

  static const bottomNavLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColor.bottomNavUnselectedLabel,
  );

  // ================= HEADINGS =================
  static const heading1 = TextStyle(
    fontSize: 25,
    fontWeight: FontWeight.bold,
    color: AppColor.textPrimary,
  );

  static const heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColor.textPrimary,
  );

  static const heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColor.textPrimary,
  );

  static const heading4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColor.textPrimary,
  );

  // ================= BODY TEXT =================
  static const bodyLg = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColor.textPrimary,
  );

  static const bodyMd = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColor.textPrimary,
  );

  static const bodySm = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColor.textPrimary,
  );

  static const caption = TextStyle(
    fontSize: 13,
    color: AppColor.textTertiary,
  );

  // ================= INPUT / FORM =================
  static const inputText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColor.textPrimary,
  );

  static const inputHint = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColor.textMuted,
  );

  static const inputLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColor.gray500,
  );

  static const inputError = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColor.statusErrorText,
  );

  // ================= BUTTON =================
  static const buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}
