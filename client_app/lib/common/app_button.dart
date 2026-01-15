import 'package:client_app/config/themes/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.content,
    this.onPressed,
    this.isLoading = false,
  });

  final String content;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: SizedBox(
        height: 56.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            foregroundColor: Colors.white,
            backgroundColor: AppColor.buttonprimaryCol,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            disabledBackgroundColor:
                AppColor.buttonprimaryCol.withOpacity(0.7),
          ),
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min, // ⭐ QUAN TRỌNG
                  children: [
                    Text(
                      content,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.arrow_right_14,
                        size: 18,
                        color: AppColor.buttonprimaryCol,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

