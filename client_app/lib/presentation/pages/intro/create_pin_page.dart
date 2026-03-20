import 'package:client_app/presentation/atoms/app_button.dart'; // 🔥 FIX IMPORT
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class CreatePinPage extends StatelessWidget {
  const CreatePinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor:
            AppColor.background ?? const Color(0xFFEFF4FB), // 🔥 nền chuẩn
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
                'Create New Pin',
                style: TextStyle(
                  color: AppColor.textpriCol ?? Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        body: Center(
          child: Column(
            children: [
              const SizedBox(height: 80),
              _titlePage(),
              const SizedBox(height: 86),
              _txtFiePinCode(context),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: AppButton(
                  content: 'Continue',
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _txtFiePinCode(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Container(
            width: 70,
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
              onChanged: (value) {
                if (value.length == 1) {
                  FocusScope.of(context).nextFocus();
                }
                if (value.isEmpty && index > 0) {
                  FocusScope.of(context).previousFocus();
                }
              },
              keyboardType: TextInputType.number,
              cursorHeight: 30,
              maxLines: 1,
              obscureText: true,
              textAlign: TextAlign.center,
              obscuringCharacter: '*',
              style: TextStyle(
                color: AppColor.textpriCol ?? Colors.black87,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              cursorColor: AppColor.textpriCol ?? Colors.black87,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12),

                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),

                /// 🔥 FIX LỖI COLOR Ở ĐÂY
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColor.buttonprimaryCol ??
                        const Color(0xFF5B8DEF),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _titlePage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Text(
        'Add a Pin Number to Make Your Account more Secure',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColor.textpriCol ?? Colors.black87,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }
}