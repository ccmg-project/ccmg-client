import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/tokens/app_color.dart';
import '../../atoms/assets/app_logo.dart';

class AuthTemplate extends StatelessWidget {
  final Widget child;

  const AuthTemplate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            // 1. Top Wave Background
            ClipPath(
              clipper: _TopWaveClipper(),
              child: Container(
                height: 380.h,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColor.authWaveTop,
                      AppColor.authWaveBottom,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 2. Decorative Circle
            Positioned(
              top: 50.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 250.w,
                  height: 250.w,
                  decoration: BoxDecoration(
                    color: AppColor.authBlobColor.withValues(alpha: 0.15),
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
                      _buildHeader(context),
                      SizedBox(height: 30.h),

                      // Content (Form Organism)
                      child,

                      SizedBox(height: 24.h),
                      Text(
                        "Phiên bản 1.0.2",
                        style: TextStyle(
                          color: AppColor.gray300,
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

  Widget _buildHeader(BuildContext context) {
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
            color: Theme.of(context).colorScheme.primary,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          "Môi Giới BĐS",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColor.gray600,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          "Chuẩn bị kiến thức vững vàng cho kỳ thi",
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColor.gray400,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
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
