import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
class ProfileAvatar extends StatelessWidget {
  final String? name;
  final VoidCallback? onAvatarTap;

  const ProfileAvatar({
    super.key,
    this.name,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppColor.primaryBlue.withValues(alpha: 0.1),
                      AppColor.primaryBlue.withValues(alpha: 0.05),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 55.r,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 50.r,
                    backgroundColor: AppColor.avatarCircleBackground,
                    child: Text(
                      _getInitial(),
                      style: AppTypography.heading1.copyWith(
                        fontSize: 40,
                        color: AppColor.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -5,
                right: -5,
                child: GestureDetector(
                  onTap: onAvatarTap,
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: AppColor.primaryBlue,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // SizedBox(height: 10.h),
          // Text(
          //   'Chọn ảnh đại diện',
          //   style: TextStyle(
          //     color: AppColor.iconUnselected,
          //     fontSize: 20.sp,
          //     fontWeight: FontWeight.w900,
          //   ),
          // ),
        ],
      ),
    );
  }

  String _getInitial() {
    if (name != null && name!.isNotEmpty) {
      return name![0].toUpperCase();
    }
    return 'U';
  }
}
