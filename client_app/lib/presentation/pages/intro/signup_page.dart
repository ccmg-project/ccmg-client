import 'package:apptomate_custom_checkbox/apptomate_custom_checkbox.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/intro/fill_profile_page.dart';
import 'package:client_app/presentation/pages/intro/signin_page.dart';
import 'package:client_app/presentation/pages/intro/terms_condition_page.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:io';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwdController = TextEditingController();
  final TextEditingController _confirmPwdController = TextEditingController();

  bool _agree = false;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _pwdController.dispose();
    _confirmPwdController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Email không hợp lệ';
    }
    return null;
  }

  String? _validatePwd(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }

    final pwd = v.trim();

    if (pwd.length < 8) {
      return 'Mật khẩu phải có ít nhất 8 ký tự';
    }

    if (!RegExp(r'[A-Z]').hasMatch(pwd)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ hoa';
    }

    if (!RegExp(r'[a-z]').hasMatch(pwd)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ thường';
    }

    if (!RegExp(r'[0-9]').hasMatch(pwd)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ số';
    }

    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(pwd)) {
      return 'Mật khẩu phải chứa ít nhất 1 ký tự đặc biệt';
    }

    return null;
  }

  String? _validateConfirmPwd(String? v) {
    if (v == null || v.isEmpty) return 'Vui lòng xác nhận mật khẩu';
    if (v != _pwdController.text) return 'Mật khẩu không khớp';
    return null;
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

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FillProfilePage(
          email: _emailController.text.trim(),
          password: _pwdController.text,
        ),
      ),
    );
    setState(() => _loading = false);
  }

  Future<void> _onAppleSignup() async {
    setState(() => _loading = true);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      // Xử lý logic đăng ký lên server của bạn tại đây
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đăng ký bằng Apple thất bại: $e')),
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
        backgroundColor: const Color(0xFFF9FAFC),
        body: Stack(
          children: [
            // 1. Top Wave Background
            ClipPath(
              clipper: _TopWaveClipper(),
              child: Container(
                height: 350.h,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 2. Decorative Circle
            Positioned(
              top: 40.h,
              right: -50.w,
              child: Container(
                width: 200.w,
                height: 200.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF93C5FD).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      // Header
                      _buildHeader(),
                      SizedBox(height: 24.h),

                      // Signup Form
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 30.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF64748B,
                              ).withValues(alpha: 0.08),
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
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(height: 24.h),

                              // Email
                              _buildLabel("Email"),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                style: TextStyle(fontSize: 14.sp),
                                decoration: _inputDecoration(
                                  hint: "Email của bạn",
                                  icon: Icons.mail_outline_rounded,
                                ),
                                validator: _validateEmail,
                              ),
                              SizedBox(height: 16.h),

                              // Password
                              _buildLabel("Mật khẩu"),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: _pwdController,
                                obscureText: _obscure,
                                style: TextStyle(fontSize: 14.sp),
                                decoration: _inputDecoration(
                                  hint: "••••••••",
                                  icon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Iconsax.eye_slash
                                          : Iconsax.eye,
                                      color: const Color(0xFF94A3B8),
                                      size: 20.sp,
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: _validatePwd,
                              ),
                              SizedBox(height: 16.h),

                              // Confirm Password
                              _buildLabel("Xác nhận mật khẩu"),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: _confirmPwdController,
                                obscureText: _obscure,
                                style: TextStyle(fontSize: 14.sp),
                                decoration: _inputDecoration(
                                  hint: "••••••••",
                                  icon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Iconsax.eye_slash
                                          : Iconsax.eye,
                                      color: const Color(0xFF94A3B8),
                                      size: 20.sp,
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: _validateConfirmPwd,
                              ),
                              SizedBox(height: 16.h),

                              // Terms Checkbox
                              Row(
                                children: [
                                  CustomCheckbox(
                                    padding: EdgeInsets.zero,
                                    activeColor: AppColor.buttonprimaryCol,
                                    value: _agree,
                                    onChanged: (value) =>
                                        setState(() => _agree = value),
                                  ),
                                  SizedBox(width: 8.w),
                                  // Expanded(
                                  //   child: Text(
                                  //     'Tôi đồng ý với Điều khoản & Điều kiện',
                                  //     style: TextStyle(
                                  //       color: const Color(0xFF64748B),
                                  //       fontWeight: FontWeight.w500,
                                  //       fontSize: 13.sp,
                                  //     ),
                                  //   ),
                                  // ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const TermsConditionPage(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Điều khoản & Điều kiện',
                                      style: TextStyle(
                                        color: const Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),

                              // Button
                              SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _onContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColor.buttonprimaryCol,
                                    foregroundColor: Colors.white,
                                    elevation: 2,
                                    shadowColor: const Color(
                                      0xFF1D4ED8,
                                    ).withValues(alpha: 0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                  ),
                                  child: _loading
                                      ? SizedBox(
                                          height: 20.h,
                                          width: 20.h,
                                          child:
                                              const CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                        )
                                      : Text(
                                          "Tiếp tục",
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),

                              SizedBox(height: 24.h),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: Colors.grey[200]),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                    ),
                                    child: Text(
                                      "Hoặc tiếp tục với",
                                      style: TextStyle(
                                        color: const Color(0xFF94A3B8),
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: Colors.grey[200]),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),

                              // Socials
                              Column(
                                children: [
                                  if (Platform.isIOS) ...[
                                    SizedBox(
                                      width: double.infinity,
                                      child: _socialButton(
                                        label: "Đăng ký bằng Apple",
                                        iconData: Icons.apple,
                                        iconColor: Colors.black,
                                        onTap: _loading ? () {} : _onAppleSignup,
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                  ],
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _socialButton(
                                          label: "Google",
                                          iconPath: AppIcons.googleIcon,
                                          onTap: () {},
                                        ),
                                      ),
                                      SizedBox(width: 16.w),
                                      Expanded(
                                        child: _socialButton(
                                          label: "Facebook",
                                          iconData: Icons.facebook,
                                          iconColor: const Color(0xFF1877F2),
                                          onTap: () {},
                                        ),
                                      ),
                                    ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        color: const Color(0xFF64748B),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 80.w,
          height: 80.w,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset(
            'assets/logo/Logo_CCMG_V4.png',
            errorBuilder: (_, __, ___) => Icon(
              Icons.person_add_rounded,
              size: 30.sp,
              color: AppColor.buttonprimaryCol,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          "Tham gia ÔnThiCCHN ngay",
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.w800,
            color: AppColor.buttonprimaryCol,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "Tạo tài khoản để bắt đầu",
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: const Color(0xFFCBD5E1), fontSize: 14.sp),
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20.sp),
      suffixIcon: suffixIcon,
      contentPadding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.red.shade200),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required VoidCallback onTap,
    String? iconPath,
    IconData? iconData,
    Color? iconColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            color: Colors.white,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (iconPath != null)
                Image.asset(iconPath, height: 22.h, width: 22.w)
              else if (iconData != null)
                Icon(iconData, color: iconColor, size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.7);

    var firstControlPoint = Offset(size.width * 0.25, size.height);
    var firstEndPoint = Offset(size.width * 0.55, size.height * 0.85);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    var secondControlPoint = Offset(size.width * 0.8, size.height * 0.75);
    var secondEndPoint = Offset(size.width, size.height * 0.9);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
