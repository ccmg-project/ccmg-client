import 'package:apptomate_custom_checkbox/apptomate_custom_checkbox.dart';
import 'package:client_app/presentation/atoms/button/app_button.dart';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/atoms/assets/app_logo.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import 'package:client_app/presentation/pages/intro/forgot_password_email_page.dart';
import 'package:client_app/presentation/pages/intro/signup_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:io';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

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

  // ---- VALIDATORS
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
      final loginUseCase = ref.read(loginUseCaseProvider);
      await loginUseCase.execute(
        _emailController.text.trim(),
        _pwdController.text,
      );

      if (!mounted) return;
      ref.invalidate(userProfileProvider);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      String message = 'Đăng nhập thất bại';
      final err = e.toString();
      if (err.contains('USER_NOT_FOUND')) {
        message = 'Không tìm thấy người dùng.';
      } else if (err.contains('WRONG_PASSWORD')) {
        message = 'Mật khẩu không đúng.';
      } else if (err.contains('INVALID_EMAIL')) {
        message = 'Email không hợp lệ.';
      } else if (err.contains('network_error')) {
        message = 'Lỗi kết nối mạng.';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onAppleLogin() async {
    setState(() => _loading = true);
    try {
      final socialAuthService = ref.read(socialAuthServiceProvider);
      final credential = await socialAuthService.signInWithApple();
      
      if (credential != null) {
        final socialLoginUseCase = ref.read(socialLoginUseCaseProvider);
        await socialLoginUseCase.execute(
          'apple', 
          credential.token,
          name: credential.name,
        );
      }

      if (!mounted) return;
      ref.invalidate(userProfileProvider);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (!mounted) return;
      // Không hiện lỗi nếu user tự cancel
      if (e.code != AuthorizationErrorCode.canceled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đăng nhập Apple thất bại: ${e.message}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng nhập thất bại. Vui lòng thử lại.')),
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
        backgroundColor: const Color(0xFFF9FAFC), // Very light cool grey
        body: Stack(
          children: [
            // 1. Top Wave Background using CustomClipper
            ClipPath(
              clipper: _TopWaveClipper(),
              child: Container(
                height: 380.h,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFE0F2FE),
                      Color(0xFFF0F9FF),
                    ], // Light Sky Blues
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 2. Decorative Circle (The "blob" behind logo)
            Positioned(
              top: 50.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 250.w,
                  height: 250.w,
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF93C5FD,
                    ).withValues(alpha: 0.15), // Blue-300 with opacity
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),

            // 3. Main Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      // Header
                      _buildHeader(),
                      SizedBox(height: 30.h),

                      // Login Form
                      Container(
                        padding: EdgeInsets.fromLTRB(24.w, 30.h, 24.w, 30.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF64748B,
                              ).withValues(alpha: 0.08), // Blue-grey shadow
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
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.buttonprimaryCol,
                                ),
                              ),
                              SizedBox(height: 24.h),

                              // Email
                              _buildLabel("Email"),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: _emailController,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF0F172A), // Slate-900
                                ),
                                decoration: _inputDecoration(
                                  hint: "Email của bạn",
                                  icon: Icons.mail_outline_rounded,
                                ),
                                validator: _validateEmail,
                              ),
                              SizedBox(height: 16.h),

                              // Password
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildLabel("Mật khẩu"),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const ForgotPasswordEmailPage(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "Quên mật khẩu?",
                                      style: TextStyle(
                                        color: AppColor.buttonprimaryCol,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              TextFormField(
                                controller: _pwdController,
                                obscureText: _obscure,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF0F172A),
                                ),
                                decoration: _inputDecoration(
                                  hint: "••••••••",
                                  icon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Iconsax.eye_slash
                                          : Iconsax.eye,
                                      color: const Color(
                                        0xFF94A3B8,
                                      ), // Slate-400
                                      size: 20.sp,
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: _validatePwd,
                              ),
                              SizedBox(height: 24.h),

                              // Button
                              SizedBox(
                                width: double.infinity,
                                height: 48.h,
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _onLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColor.buttonprimaryCol, // Blue-700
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
                                          "Đăng nhập",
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
                                        color: const Color(
                                          0xFF94A3B8,
                                        ), // Slate-400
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
                                        label: "Tiếp tục với Apple",
                                        iconData: Icons.apple,
                                        iconColor: Colors.black,
                                        onTap: _loading ? () {} : _onAppleLogin,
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

                      SizedBox(height: 24.h),
                      Text(
                        "Phiên bản 1.0.2",
                        style: TextStyle(
                          color: const Color(0xFFCBD5E1), // Slate-300
                          fontSize: 12.sp,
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
        color: const Color(0xFF64748B), // Slate-500
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 100.w,
          height: 100.w,
          padding: EdgeInsets.all(20.w),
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
            AppLogo.appLogo,
            errorBuilder: (_, __, ___) => Icon(
              Icons.school_rounded,
              size: 40.sp,
              color: AppColor.buttonprimaryCol,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          "ÔnThiCCHN",
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w800,
            color: AppColor.buttonprimaryCol,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "Môi Giới BĐS",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569), // Slate-600
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          "Chuẩn bị kiến thức vững vàng cho kỳ thi",
          style: TextStyle(
            fontSize: 13.sp,
            color: const Color(0xFF94A3B8), // Slate-400
            fontWeight: FontWeight.w400,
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
      hintStyle: TextStyle(
        color: const Color(0xFFCBD5E1), // Slate-300
        fontSize: 14.sp,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF94A3B8), // Slate-400
        size: 20.sp,
      ),
      suffixIcon: suffixIcon,
      contentPadding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: const Color(0xFFE2E8F0)), // Slate-200
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: Color(0xFF3B82F6),
          width: 1.5,
        ), // Blue-500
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
            border: Border.all(color: const Color(0xFFE2E8F0)), // Slate-200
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
                  color: const Color(0xFF334155), // Slate-700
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

    // Organic wave curve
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
