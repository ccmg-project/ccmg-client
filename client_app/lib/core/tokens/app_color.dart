import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppColor {
  AppColor._();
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

  // Nền nhẹ cho các dòng danh sách (Câu đúng, câu sai, chưa trả lời)
  static const reviewCorrectBg = Color(0xFFE8F5E9); // Xanh lá cực nhạt
  static const reviewIncorrectBg = Color(0xFFFFEBEE); // Đỏ cực nhạt
  static const reviewNotAnsweredBg = Color(0xFFFFF3E0); // Cam cực nhạt

  // Màu cho text/icon chấm điểm
  static const reviewCorrectText = Color(0xFF2E7D32); // Xanh lá đậm
  static const reviewIncorrectText = Color(0xFFC62828); // Đỏ đậm
  static const reviewNotAnsweredText = Color(0xFFEF6C00); // Cam đậm
  
  // Màu dùng trong Exam (Review và Inside Exam)
  static const examCorrectFill = Color(0xFF22C55E); // Màu xanh lá khi đúng
  static const examCorrectBg = Color(0xFFF0FDF4); // Nền câu đúng
  static const examWrongFill = Color(0xFFEF4444); // Màu đỏ khi sai
  static const examWrongBg = Color(0xFFFEF2F2); // Nền câu sai
  static const examExplanationBg = Color(0xFFFEF9C3); // Nền vàng giải thích
  static const examExplanationBorder = Color(0xFFFDE047); // Viền vàng giải thích
  static const examCircleBlueGray = Color(0xFFD0DEE8); // Xanh lơ nhạt dùng cho nút chọn
  static const examPrimaryNavy = Color(0xFF1E3365); // Màu xanh Navy cho chữ chính
  static const examBookmarkYellow = Color(0xFFF59E0B); // Vàng cho đánh dấu (bookmark)
  
  static const reviewText = Colors.white;
  static const reviewBg = Colors.white;

  /* ================= BORDER / DIVIDER ================= */

  static const border = Color(0xFFE0E6ED);
  static const divider = Color(0xFFE5EBF1);

  // ================= BRAND =================
  static const brandPrimary = Color(0xFF202244);
  static const brandSecondary = Color(0xFF4A708B);
  static const brandAccent = Color(0xFFC8D9E6);
  static const brandBackground = Color(0xFFEEF5FA);
  static const brandInteractive = Color(0xFF7A9AB5);
  static const brandStar = Color(0xFFFBBF24);

  // ================= BOTTOM NAV =================
  static const bottomNavBackground = Color(0xFFFFFFFF);
  static const bottomNavSelectedIcon = Color(0xFF2F5D8A);
  static const bottomNavUnselectedIcon = Color(0xFF94A3B8);
  static const bottomNavSelectedLabel = Color(0xFF2F5D8A);
  static const bottomNavUnselectedLabel = Color(0xFF64748B);
  static const bottomNavBorder = Color(0xFFF1F5F9);

  // ================= DRAWER =================
  static const drawerBackground = Color(0xFFFFFFFF);
  static const drawerHeaderBorder = Color(0xFFE2E8F0);
  static const drawerItemBackground = Color(0xFFFFFFFF);
  static const drawerItemHover = Color(0xFFF8FAFC);

  // ================= CARD =================
  static const cardBackground = Color(0xFFFFFFFF);
  static const cardNumberBackground = Color(0xFFE8F1F8);
  static const cardNumberText = Color(0xFF5B8DB8);

  // ================= ANSWER =================
  static const answerUnselectedBackground = Color(0xFFFFFFFF);
  static const answerUnselectedBorder = Color(0xFFF1F5F9);
  static const answerUnselectedCircle = Color(0xFFC8D9E6);

  static const answerSelectedBackground = Color(0xFFEEF5FA);
  static const answerSelectedBorder = Color(0xFF1E3A8A);
  static const answerSelectedText = Color(0xFF1E3A8A);
  static const answerSelectedCircle = Color(0xFF1E3A8A);

  // ================= ANNOUNCEMENT =================
  static const announcementBackground = Color(0xFFFFF0D6);
  static const announcementBorder = Color(0xFFFFEDD5);
  static const announcementIcon = Color(0xFFEA580C);
  static const announcementText = Color(0xFF431407);

  // ================= CATEGORY =================
  static const categoryBasicBackground = Color(0xFFE3F2FD);
  static const categoryBasicText = Color(0xFF1565C0);
  static const categoryBasicBorder = Color(0xFFBBDEFB);

  static const categoryProfessionalBackground = Color(0xFFF3E5F5);
  static const categoryProfessionalText = Color(0xFF7B1FA2);
  static const categoryProfessionalBorder = Color(0xFFE1BEE7);

  // ================= INFO =================
  static const infoBlueBackground = Color(0xFFEFF6FF);
  static const infoBlueIcon = Color(0xFF3B82F6);

  static const infoPurpleBackground = Color(0xFFFAF5FF);
  static const infoPurpleIcon = Color(0xFFA855F7);

  // ================= STATUS =================
  static const statusCompletedBackground = Color(0xFFB8D4E6);
  static const statusCompletedText = Color(0xFF1E3A5F);

  static const statusNotStartedBackground = Color(0xFF6B7280);
  static const statusNotStartedText = Color(0xFFFFFFFF);

  static const statusSuccessBackground = Color(0xFFDCFCE7);
  static const statusSuccessText = Color(0xFF15803D);
  static const statusSuccessFill = Color(0xFF22C55E);

  static const statusErrorBackground = Color(0xFFFEE2E2);
  static const statusErrorText = Color(0xFFB91C1C);
  static const statusErrorFill = Color(0xFFEF4444);

  // ================= GRAY SCALE =================
  static const gray50 = Color(0xFFF8FAFC);
  static const gray100 = Color(0xFFF1F5F9);
  static const gray200 = Color(0xFFE2E8F0);
  static const gray300 = Color(0xFFCBD5E1);
  static const gray400 = Color(0xFF94A3B8);
  static const gray500 = Color(0xFF64748B);
  static const gray600 = Color(0xFF475569);
  static const gray700 = Color(0xFF334155);
  static const gray800 = Color(0xFF1E293B);
  static const gray900 = Color(0xFF0F172A);

  // ================= BACKGROUND =================
  static const backgroundPrimary = Color(0xFFFFFFFF);
  static const backgroundSecondary = Color(0xFFF8FAFC);
  static const backgroundTertiary = Color(0xFFF8FAFC);
  static const backgroundNavy = Color(0xFF202244);

  // ================= TEXT =================
  // static const textPrimary = Color(0xFF202244);
  // static const textSecondary = Color(0xFF545454);
  static const textTertiary = Color(0xFF4A708B);
  static const textMuted = Color(0xFF94A3B8);

  static const textWhite = Color(0xFFFFFFFF);
  static const textError = Color(0xFFEF4444);
  static const textSuccess = Color(0xFF10B981);
  static const textWarning = Color(0xFFF59E0B);

  // ================= SOCIAL =================
  static const facebookBlue = Color(0xFF1877F2);

  // ================= AUTH TEMPLATE =================
  static const authWaveTop = Color(0xFFE0F2FE);
  static const authWaveBottom = Color(0xFFF0F9FF);
  static const authBlobColor = Color(0xFF93C5FD);
}
