import 'package:client_app/common/app_button.dart';
import 'package:client_app/config/assets/app_logo.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/atoms/app_button.dart';
import 'package:client_app/presentation/pages/intro/signin_page.dart';
import 'package:client_app/presentation/pages/intro/signup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(AppLogo.appLogo, width: 350.w, height: 350.h),
              SizedBox(height: 20.h),
              Text(
                'Phương thức đăng nhập',
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20.h),
              Text("Hoặc", style: TextStyle(fontSize: 16.sp)),
              SizedBox(height: 20.h),
              AppButton(
                content: 'Đăng nhập với tài khoản của bạn',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SigninPage()),
                  );
                },
              ),

              // ElevatedButton(
              //   onPressed: () {
              //    Navigator.push(
              //       context,
              //       MaterialPageRoute(builder: (context) => const SigninPage()),
              //     );

              //   },
              //   style: ElevatedButton.styleFrom(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: 12.w,
              //       vertical: 10.h,
              //     ),
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(30.r),
              //     ),
              //   ),
              //   child: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Text(
              //         'Đăng nhập với tài khoản của bạn',
              //         style: TextStyle(fontSize: 18.sp),
              //       ),
              //       SizedBox(width: 10.w),
              //       Container(
              //         padding: EdgeInsets.all(8.w),
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           // borderRadius: BorderRadius.circular(4.r),
              //           shape: BoxShape.circle,
              //         ),
              //         child: Icon(
              //           Icons.arrow_forward,
              //           color: Theme.of(context).primaryColor,
              //           size: 18.w,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Nếu bạn chưa có tài khoản?",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SignupPage(),
                        ),
                      );
                    },
                    child: Text(
                      'Đăng ký',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColor.buttonprimaryCol,
                        color: AppColor.buttonprimaryCol,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
