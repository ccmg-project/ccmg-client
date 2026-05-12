import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/tokens/app_radius.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/molecules/auth/custom_text_field.dart';
import 'package:client_app/presentation/molecules/auth/social_button.dart';
import 'package:client_app/core/utils/validators.dart';
import 'package:client_app/presentation/pages/intro/forgot_password_email_page.dart';
import 'package:client_app/presentation/pages/auth/signup_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:client_app/logic/auth/data/datasources/social_auth_service.dart';

class LoginFormOrganism extends ConsumerStatefulWidget {
  const LoginFormOrganism({super.key});

  @override
  ConsumerState<LoginFormOrganism> createState() => _LoginFormOrganismState();
}

class _LoginFormOrganismState extends ConsumerState<LoginFormOrganism> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _pwdController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _pwdController.dispose();
    super.dispose();
  }



  Future<void> _onLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final loginUseCase = ref.read(loginUseCaseProvider);
      await loginUseCase.execute(
        _emailController.text.trim(),
        _pwdController.text,
      );

      if (!mounted) return;
      ref.invalidate(userProfileProvider);
      AppNavigator.pushAndRemoveUtil(context, const MainScreen());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onSocialLogin(String provider) async {
    setState(() => _loading = true);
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
        
        if (!mounted) return;
        ref.invalidate(userProfileProvider);
        AppNavigator.pushAndRemoveUtil(context, const MainScreen());
      } else {
        throw Exception('Không lấy được thông tin xác thực từ $provider');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi đăng nhập social: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 30.h, 24.w, 30.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl.r),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray500.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Đăng nhập",
              style: AppTypography.heading1.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: 24.h),

            // Email
            CustomTextField(
              label: "Email",
              hint: "Email của bạn",
              icon: Icons.mail_outline_rounded,
              controller: _emailController,
              validator: AppValidators.validateEmail,
            ),
            SizedBox(height: 16.h),

            // Password
            CustomTextField(
              label: "Mật khẩu",
              hint: "••••••••",
              icon: Icons.lock_outline_rounded,
              controller: _pwdController,
              obscureText: _obscure,
              validator: AppValidators.validatePassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure ? Iconsax.eye_slash : Iconsax.eye,
                  color: AppColor.gray400,
                  size: 20.sp,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              topTrailing: GestureDetector(
                onTap: () {
                  AppNavigator.push(context, const ForgotPasswordEmailPage());
                },
                child: Text(
                  "Quên mật khẩu?",
                  style: AppTypography.bodySm.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: _loading ? null : _onLogin,
                style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                  elevation: WidgetStateProperty.all(2),
                  shadowColor: WidgetStateProperty.all(
                    AppColor.primaryBlue.withValues(alpha: 0.3),
                  ),
                ),
                child: _loading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.h,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Đăng nhập",
                        style: AppTypography.buttonText,
                      ),
              ),
            ),

            SizedBox(height: 24.h),

            // Divider
            Row(
              children: [
                Expanded(child: Divider(color: AppColor.gray200)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Text(
                    "Hoặc tiếp tục với",
                    style: AppTypography.bodySm.copyWith(color: AppColor.gray400),
                  ),
                ),
                Expanded(child: Divider(color: AppColor.gray200)),
              ],
            ),
            SizedBox(height: 24.h),

            // Socials
            Row(
              children: [
                Expanded(
                  child: SocialButton(
                    label: "Google",
                    iconPath: AppIcons.googleIcon,
                    onTap: () => _onSocialLogin('google'),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: SocialButton(
                    label: "Facebook",
                    iconData: Icons.facebook,
                    iconColor: const Color(0xFF1877F2),
                    onTap: () => _onSocialLogin('facebook'),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: SocialButton(
                    label: "Apple",
                    iconPath: AppIcons.apppleIcon,
                    onTap: () => _onSocialLogin('apple'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Sign Up
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Chưa có tài khoản? ",
                  style: AppTypography.bodyMd.copyWith(color: AppColor.gray500),
                ),
                GestureDetector(
                  onTap: () {
                    AppNavigator.pushReplacement(context, const SignupPage());
                  },
                  child: Text(
                    "Đăng ký ngay",
                    style: AppTypography.bodyMd.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
