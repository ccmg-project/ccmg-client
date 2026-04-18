import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/molecules/auth/social_button.dart';
import 'package:client_app/presentation/pages/auth/signup_page.dart';
import 'package:client_app/presentation/pages/auth/signin_page.dart';

class SocialAuthOrganism extends StatelessWidget {
  const SocialAuthOrganism({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Let\'s you in',
          style: TextStyle(
            color: AppColor.gray800,
            fontWeight: FontWeight.bold,
            fontSize: 24.sp,
          ),
        ),
        SizedBox(height: 32.h),

        // Google
        SocialButton(
          label: "Continue with Google",
          iconPath: AppIcons.googleIcon,
          onTap: () {
            // TODO: Implement Google Sign In
          },
        ),
        SizedBox(height: 16.h),

        // Apple
        SocialButton(
          label: "Continue with Apple",
          iconPath: AppIcons.apppleIcon,
          onTap: () {
            // TODO: Implement Apple Sign In
          },
        ),
        SizedBox(height: 32.h),

        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: AppColor.gray200)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                "hoặc",
                style: TextStyle(
                  color: AppColor.gray400,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Expanded(child: Divider(color: AppColor.gray200)),
          ],
        ),
        SizedBox(height: 32.h),

        // Sign In Button
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton(
            onPressed: () {
              AppNavigator.push(context, const SigninPage());
            },
            child: const Text("Đăng nhập bằng mật khẩu"),
          ),
        ),
        SizedBox(height: 32.h),

        // Sign Up Link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Chưa có tài khoản? ",
              style: TextStyle(color: AppColor.gray500, fontSize: 14.sp),
            ),
            GestureDetector(
              onTap: () {
                AppNavigator.push(context, const SignupPage());
              },
              child: Text(
                "Đăng ký ngay",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
