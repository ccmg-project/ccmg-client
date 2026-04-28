import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTheme {
  static final lightTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xffF5F9FF),
    brightness: Brightness.light,
    fontFamily: 'Roboto',
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColor.buttonprimaryCol,
        foregroundColor: Colors.white,
        textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    ),
    colorScheme: const ColorScheme.light(
      primary: AppColor.buttonprimaryCol,
      surface: Colors.white,
    ),
  );

  static final darkTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColor.buttonprimaryCol,
        foregroundColor: Colors.white,
        textStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: AppColor.buttonprimaryCol,
      surface: Color(0xFF1E293B),
    ),
  );
}
