import 'package:client_app/common/app_button.dart';
import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/config/assets/app_logo.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/auth.controller.dart';
import 'package:client_app/presentation/pages/intro/forgot_password_email_page.dart';
import 'package:client_app/presentation/pages/intro/signup_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class SigninPage extends ConsumerStatefulWidget {
  const SigninPage({super.key});

  @override
  ConsumerState<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends ConsumerState<SigninPage> {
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

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email là bắt buộc';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Email không hợp lệ';
  }

  String? _validatePwd(String? v) {
    if (v == null || v.isEmpty) return 'Mật khẩu là bắt buộc';
    if (v.length < 6) return 'Ít nhất 6 ký tự';
    return null;
  }

  Future<void> _onLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      await ref.read(authControllerProvider).signIn(
            email: _emailController.text.trim(),
            password: _pwdController.text,
          );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập thất bại')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColor.appBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  _buildHeader(),
                  SizedBox(height: 30.h),

                  /// FORM
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            "Đăng nhập",
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColor.buttonprimaryCol,
                            ),
                          ),
                          SizedBox(height: 20.h),

                          /// EMAIL
                          TextFormField(
                            controller: _emailController,
                            decoration: _inputDecoration(
                              "Email",
                              Icons.mail_outline,
                            ),
                            validator: _validateEmail,
                          ),
                          SizedBox(height: 16.h),

                          /// PASSWORD
                          TextFormField(
                            controller: _pwdController,
                            obscureText: _obscure,
                            decoration: _inputDecoration(
                              "Mật khẩu",
                              Icons.lock_outline,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Iconsax.eye_slash
                                      : Iconsax.eye,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: _validatePwd,
                          ),

                          SizedBox(height: 10.h),

                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ForgotPasswordEmailPage(),
                                ),
                              ),
                              child: Text(
                                "Quên mật khẩu?",
                                style: TextStyle(
                                  color: AppColor.buttonprimaryCol,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 20.h),

                          /// BUTTON
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _onLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColor.buttonprimaryCol,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12.r),
                                ),
                              ),
                              child: _loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : Text(
                                      "Đăng nhập",
                                      style: TextStyle(fontSize: 16.sp),
                                    ),
                            ),
                          ),

                          SizedBox(height: 20.h),

                          /// SIGNUP
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Chưa có tài khoản? "),
                              GestureDetector(
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const SignupPage()),
                                ),
                                child: Text(
                                  "Đăng ký",
                                  style: TextStyle(
                                    color:
                                        AppColor.buttonprimaryCol,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColor.textSecondCol),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColor.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide:
            BorderSide(color: AppColor.buttonprimaryCol),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Image.asset(AppLogo.appLogo, height: 80.h),
        SizedBox(height: 10.h),
        Text(
          "ÔnThiCCHN",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.buttonprimaryCol,
          ),
        ),
      ],
    );
  }
}