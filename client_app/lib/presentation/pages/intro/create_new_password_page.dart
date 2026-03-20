import 'package:client_app/presentation/atoms/app_button.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class CreateNewPasswordPage extends StatelessWidget {
  const CreateNewPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background ?? const Color(0xFFEFF4FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            IconButton(
              onPressed: () => AppNavigator.pop(context),
              icon: const Icon(Iconsax.arrow_left, size: 26),
              color: AppColor.textpriCol ?? Colors.black87,
            ),
            Text(
              'Forgot Password',
              style: TextStyle(
                color: AppColor.textpriCol ?? Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _titlePage(),
            const SizedBox(height: 25),
            _textFieldPwd(),
            const SizedBox(height: 20),
            _textFieldNewPwd(),
            const SizedBox(height: 50),

            AppButton(
              content: 'Continue',
              onPressed: () {
                showSuccessDialog(
                  context,
                  title: 'Lưu thành công',
                  message: 'Dữ liệu đã được lưu vào hệ thống.',
                  autoCloseAfter: const Duration(seconds: 2),
                  barrierDismissible: false,
                );
              },
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hint) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.white ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        cursorColor: AppColor.buttonprimaryCol ?? const Color(0xFF5B8DEF),
        obscureText: true,
        style: TextStyle(color: AppColor.textpriCol ?? Colors.black87),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: AppColor.textSecondCol ?? Colors.grey),
          prefixIcon: Icon(Iconsax.lock,
              color: AppColor.textSecondCol ?? Colors.grey),
          suffixIcon: IconButton(
            onPressed: () {},
            icon: Icon(Iconsax.eye_slash,
                size: 20,
                color: AppColor.textSecondCol ?? Colors.grey),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

          /// 🔥 FIX LỖI Ở ĐÂY
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: AppColor.buttonprimaryCol ??
                  const Color(0xFF5B8DEF),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _textFieldPwd() {
    return _buildTextField('Password');
  }

  Widget _textFieldNewPwd() {
    return _buildTextField('New Password');
  }

  Widget _titlePage() {
    return Text(
      'Create Your New Password',
      style: TextStyle(
        color: AppColor.textpriCol ?? Colors.black87,
        fontWeight: FontWeight.w700,
        fontSize: 18,
      ),
    );
  }
}