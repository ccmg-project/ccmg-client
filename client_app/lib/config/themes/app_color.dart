import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppColor {
  static const buttonprimaryCol = Color(0xff4A90E2);
  static const buttomSecondCol = Color(0xff167F71);
  static const buttomThirdCol = Color(0xffFF6B00);
  static const purple = Color(0xff9900FF);
  static const textpriCol = Color(0xff202344);
  static const primaryBackgroundColor = Color(0xFF141721);
  static const primaryBlue = Color(0xFF2196F3); // Màu xanh dương chính
  static const priexit = Color(0xFFFD3A3A);

  /* ================= PRIMARY ================= */

  // Màu chính (icon active, text active, highlight)
  static const primary = Color(0xFF1F3F5C);

  //CircleAvatar background
  static const avatarCircleBackground = Color(0xFFDBEAFE);
  static const textDrawer = Color(0xFF1E65B6);

  // Primary nhạt hơn (icon unselected, phụ)
  static const primaryVariant = Color(0xFF2F5D8A);

  // AppBar
  static const priAppbar = Color(0xFFD4EAFA);



  /* ================= BACKGROUND ================= */

  // Nền toàn app
  static const appBackground = Color(0xFFEEF5FA);

  // Nền card
  static const surface = Colors.white;

  // Nền input / textfield
  static const inputBackgroundColor = Color(0xFFFFFFFF);

  /* ================= TEXT ================= */

  // Text chính (title)
  static const textPrimary = Color(0xFF202344);

  // Text phụ (subtitle, hint)
  static const textSecondary = Color(0xFF5F6C7B);

  // Text disabled
  static const textDisabled = Color(0xFF9AA5B1);

  /* ================= ICON ================= */

  // Icon được chọn (BottomNav, AppBar)
  static const iconSelected = Color(0xFF1F3F5C);

  // Icon chưa chọn
  static const iconUnselected = Color(0xFF2F5D8A);

  /* ================= BUTTON ================= */

  static const buttonPrimary = Color(0xFF2F5D8A);
  static const buttonSecondary = Color(0xFF167F71);
  static const buttonWarning = Color(0xFFFF6B00);
  static const buttonPurple = Color(0xFF9900FF);

  /* ================= STATUS / BADGE ================= */

  // ===== Home/Course ===== //

  // Đang học
  static const statusLearning = Color(0xFF8DB9EC);
  static const textLearning = Color(0xFF155DFC);

  // Đã học
  static const statusCompleted = Color(0xFFC9F9CA);
  static const textCompleted = Color(0xFF167F71);

  // Chưa học
  static const statusNotStarted = Color(0xFFFFBCBC);
  static const textNotStarted = Color(0xFFFD3A3A);

  // ===== Exam ===== //
  // static const statusNotStartedExam = Color(0xFF6B7280);
  // static const statusCompletedExam = Color(0xFFBADFFC);

  /* ================= Toggle ================= */

  static const toggleTopic = Color(0xFFD3D3D3);

  /* ================= EXAM / REVIEW STATUS ================= */

  // Màu nền nhẹ cho các dòng danh sách
  static const reviewCorrectBg = Color(0xFFE8F5E9);  // Xanh lá cực nhạt
  static const reviewIncorrectBg = Color(0xFFFFEBEE); // Đỏ cực nhạt
  static const reviewNotAnsweredBg = Color(0xFFFFF3E0); // Cam cực nhạt

  // Màu cho các nút tròn và icon
  static const reviewCorrectText = Color(0xFF2E7D32);   // Xanh lá đậm
  static const reviewIncorrectText = Color(0xFFC62828); // Đỏ đậm
  static const reviewNotAnsweredText = Color(0xFFEF6C00); // Cam đậm

  static const reviewText = Colors.white;
  static const reviewBg = Colors.white;

  /* ================= BORDER / DIVIDER ================= */

  static const border = Color(0xFFE0E6ED);
  static const divider = Color(0xFFE5EBF1);
}