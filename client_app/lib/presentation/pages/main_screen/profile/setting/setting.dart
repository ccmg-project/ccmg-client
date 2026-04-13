import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Định nghĩa màu xanh dương chung
const Color primaryBlue = Color(0xFF1877F2);

class GeneralSettingsPage extends StatefulWidget {
  const GeneralSettingsPage({super.key});

  @override
  State<GeneralSettingsPage> createState() => _GeneralSettingsPageState();
}

class _GeneralSettingsPageState extends State<GeneralSettingsPage> {
  // Trạng thái cho các cài đặt (Dịch và tùy chỉnh nội dung)
  bool _specialOffers = true; // Ưu đãi đặc biệt
  bool _soundEnabled = true; // Âm thanh
  bool _vibrateEnabled = false; // Rung
  bool _generalNotification = true; // Thông báo chung
  bool _promoDiscount = false; // Khuyến mãi & Giảm giá
  bool _paymentOptions = true; // Tùy chọn Thanh toán (Lưu thẻ)
  bool _appUpdate = true; // Cập nhật ứng dụng
  bool _newServiceAvailable = false; // Dịch vụ mới (Tính năng ôn tập mới)
  bool _newTipsAvailable = false; // Mẹo mới (Kiến thức/mẹo ôn tập mới)

  // Widget helper cho mỗi mục Switch - Tùy chỉnh để hiện đại hơn
  Widget _buildButtonTile({
    required Widget icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onChanged(!value), // Cho phép tap toàn bộ tile
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryBlue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: value ? primaryBlue : AppColor.brandSecondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.9, // Làm switch nhỏ gọn hơn
                child: Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: primaryBlue,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground, // Nền sáng nhẹ cho hiện đại
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        leading: const BackButton(color: Colors.black),
        title: Text(
          "Cài đặt",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 20,
          ),
          textAlign: TextAlign.left,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        // centerTitle: true, // Căn giữa title cho đẹp
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(
              "Tài khoản",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
              textAlign: TextAlign.left,
            ),
            SizedBox(height: 10.h),
            _buildButtonTile(
              icon: SvgPicture.asset(AppVector.iconLock),
              title: "Quản lý tài khoản",
              onTap: () {
                // Xử lý khi nhấn vào Quản lý tài khoản
              },
            ),
            _buildButtonTile(
              icon: SvgPicture.asset(AppVector.iconSecurity),
              title: "Bảo mật",
              onTap: () {},
            ),
            SizedBox(height: 20.h),
            Text(
              "Thông báo",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
              textAlign: TextAlign.left,
            ),
            SizedBox(height: 10.h),
            _buildSwitchTile(
              icon: Icons.notifications_active,
              title: "Thông báo chung",
              value: _generalNotification,
              onChanged: (val) {
                setState(() {
                  _generalNotification = val;
                });
              },
            ),
            _buildSwitchTile(
              icon: Icons.email,
              title: "Thông báo email",
              value: _promoDiscount,
              onChanged: (val) {
                setState(() {
                  _promoDiscount = val;
                });
              },
            ),
            SizedBox(height: 20.h),
            Text(
              "Giao diện",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
              textAlign: TextAlign.left,
            ),
            SizedBox(height: 10.h),
            _buildSwitchTile(
              icon: Icons.brightness_6,
              title: "Chế độ tối",
              value: _soundEnabled,
              onChanged: (val) {
                setState(() {
                  _soundEnabled = val;
                });
              },
            ),
            SizedBox(height: 30.h),
            Center(
              child: Container(
                // height: 40.h,
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Xóa tài khoản",
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    SvgPicture.asset(
                      AppVector.iconDeleteForever,
                      // color: Colors.red.shade400,
                      width: 15.w,
                      height: 15.h,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Center(
              child: Text(
                "Phiên bản 1.0.0",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColor.textpriCol.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
