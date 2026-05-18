import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/molecules/auth/social_button.dart';
import 'package:client_app/presentation/pages/auth/signup_page.dart';
import 'package:client_app/presentation/pages/auth/signin_page.dart';

import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/logic/auth/data/datasources/social_auth_service.dart';

class SocialAuthOrganism extends ConsumerWidget {
  const SocialAuthOrganism({super.key});

  Future<void> _handleSocialLogin(
    BuildContext context,
    WidgetRef ref,
    String provider,
  ) async {
    try {
      final socialAuthService = ref.read(socialAuthServiceProvider);
      SocialAuthCredential? credential;

      if (provider == 'google') {
        credential = await socialAuthService.signInWithGoogle();
      } else if (provider == 'facebook') {
        credential = await socialAuthService.signInWithFacebook();
      } else if (provider == 'apple') {
        credential = await socialAuthService.signInWithApple();
      }

      if (credential != null) {
        final socialLoginUseCase = ref.read(socialLoginUseCaseProvider);
        await socialLoginUseCase.execute(
          provider, 
          credential.token, 
          name: credential.name,
        );

        if (!context.mounted) return;
        AppNavigator.pushAndRemoveUtil(context, const MainScreen());
      } else {
        throw Exception('Không lấy được thông tin xác thực từ $provider');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi đăng nhập social: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

        SocialButton(
          label: "Continue with Google",
          iconPath: AppIcons.googleIcon,
          onTap: () => _handleSocialLogin(context, ref, 'google'),
        ),
        SizedBox(height: 16.h),

        // Facebook
        SocialButton(
          label: "Continue with Facebook",
          iconData: Icons.facebook,
          iconColor: const Color(0xFF1877F2),
          onTap: () => _handleSocialLogin(context, ref, 'facebook'),
        ),
        SizedBox(height: 16.h),

        // Apple
        SocialButton(
          label: "Continue with Apple",
          iconPath: AppIcons.apppleIcon,
          onTap: () => _handleSocialLogin(context, ref, 'apple'),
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
