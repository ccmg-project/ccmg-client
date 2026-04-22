import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';

class ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  const ProfileTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white, // Nền trắng cho từng ô
        borderRadius: BorderRadius.circular(30.r), // Bo tròn thành viên thuốc
      ),
      child: ListTile(
        contentPadding: EdgeInsets.only(left: 6.w, right: 16.w, top: 4.h, bottom: 4.h),
        leading: Container(
          padding: EdgeInsets.all(12.w),
          decoration: const BoxDecoration(
            color: Color(0xFFDCE6F1), // Ô tròn xanh nhạt chứa Icon
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF2C3E50), size: 24.sp),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            color: AppColor.gray800,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(
                  color: AppColor.primaryBlue,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            if (trailing != null) SizedBox(width: 8.w),
            Icon(
              Icons.chevron_right, // Mũi tên thanh mảnh
              size: 24.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.r),
        ),
      ),
    );
  }
}
