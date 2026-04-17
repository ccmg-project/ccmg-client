import 'package:apptomate_custom_checkbox/apptomate_custom_checkbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/molecules/auth/custom_text_field.dart';
import 'package:client_app/presentation/molecules/auth/social_button.dart';
import 'package:client_app/presentation/pages/intro/terms_condition_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:client_app/presentation/pages/intro/fill_profile_page.dart';
import 'package:client_app/presentation/pages/auth/signin_page.dart';
import 'package:client_app/core/utils/validators.dart';

class SignupFormOrganism extends ConsumerStatefulWidget {
  const SignupFormOrganism({super.key});

  @override
  ConsumerState<SignupFormOrganism> createState() => _SignupFormOrganismState();
}

class _SignupFormOrganismState extends ConsumerState<SignupFormOrganism> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _pwdController = TextEditingController();
  final _confirmPwdController = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _agree = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _pwdController.dispose();
    _confirmPwdController.dispose();
    super.dispose();
  }



  Future<void> _onContinue() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) return;

    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đồng ý với Điều khoản & Điều kiện'),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    if (!mounted) return;

    AppNavigator.push(
      context,
      FillProfilePage(
        email: _emailController.text.trim(),
        password: _pwdController.text,
      ),
    );
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24.r),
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
              "Tạo tài khoản",
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColor.gray800,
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
            ),
            SizedBox(height: 16.h),

            // Confirm Password
            CustomTextField(
              label: "Xác nhận mật khẩu",
              hint: "••••••••",
              icon: Icons.lock_outline_rounded,
              controller: _confirmPwdController,
              obscureText: _obscureConfirm,
              validator: (v) => AppValidators.validateConfirmPassword(v, _pwdController.text),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Iconsax.eye_slash : Iconsax.eye,
                  color: AppColor.gray400,
                  size: 20.sp,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            SizedBox(height: 16.h),

            // Terms Checkbox
            Row(
              children: [
                CustomCheckbox(
                  padding: EdgeInsets.zero,
                  activeColor: AppColor.buttonprimaryCol,
                  value: _agree,
                  onChanged: (value) => setState(() => _agree = value),
                ),
                SizedBox(width: 8.w),
                TextButton(
                  onPressed: () {
                    AppNavigator.push(context, const TermsConditionPage());
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Điều khoản & Điều kiện',
                    style: TextStyle(
                      color: AppColor.gray500,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Nút Tiếp Tục
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: _loading ? null : _onContinue,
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
                          color: AppColor.textWhite,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Tiếp tục",
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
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
                    style: TextStyle(
                      color: AppColor.gray400,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                    ),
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
                    onTap: () {},
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: SocialButton(
                    label: "Facebook",
                    iconData: Icons.facebook,
                    iconColor: AppColor.facebookBlue,
                    onTap: () {},
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Sign In Link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Đã có tài khoản? ",
                  style: TextStyle(color: AppColor.gray500, fontSize: 14.sp),
                ),
                GestureDetector(
                  onTap: () {
                    AppNavigator.pushReplacement(context, const SigninPage());
                  },
                  child: Text(
                    "Đăng nhập",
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
        ),
      ),
    );
  }
}
