import 'package:client_app/models/user.model.dart';
import 'package:client_app/views/main_screen/profile/edit_profile/edit_profile.dart';
import 'package:client_app/views/main_screen/profile/language/language.dart';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/views/main_screen/profile/notification/notification_setting.dart';
import 'package:client_app/views/main_screen/profile/setting/setting.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../intro/terms_condition_page.dart';
import 'Security/security.dart';
import 'helpcenter/helpcenter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream:
            uid != null
                ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .snapshots()
                : null,
        builder: (context, snapshot) {
          // Default data while loading or if error
          String userName = 'User';
          String email = user?.email ?? '';
          String initial = '';

          UserModel? userModel;
          if (snapshot.hasData &&
              snapshot.data != null &&
              snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            if (uid != null) {
              data['uid'] = uid;
            }
            try {
              userModel = UserModel.fromFirestore(data);
              userName = userModel!.userName;
              email = userModel!.email;
            } catch (e) {
              userName = data['userName'] ?? 'User';
              email = data['email'] ?? email;
            }
          }

          if (userName.isNotEmpty) {
            initial = userName[0].toUpperCase();
          }

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20.r,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Header với ảnh đại diện hiện đại hơn
                Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Background Header
                    Container(
                      height: 140.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:
                            AppColor.buttonprimaryCol, // Dùng màu chung của App
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.buttonprimaryCol.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(top: 50.h),
                        child: Text(
                          "Hồ sơ cá nhân",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Avatar
                    Positioned(
                      bottom: -50.h,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 50.r,
                              backgroundColor: const Color(0xFFF0F4FC),
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 36.sp,
                                  color: AppColor.buttonprimaryCol,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: const BoxDecoration(
                              color: AppColor.buttomSecondCol,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 70.h),

                // Container thông tin người dùng và danh sách chức năng chung
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Thông tin người dùng
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Column(
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              email,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Danh sách chức năng
                      Column(
                        children: [
                          _buildProfileTile(
                            Icons.person_outline,
                            'Chỉnh sửa tài khoản',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          EditProfilePage(user: userModel),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(
                            Icons.settings_outlined,
                            'Cài đặt',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => const GeneralSettingsPage(),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(
                            Icons.notifications_none,
                            'Thông báo',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const NotificationSettingPage(),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(
                            Icons.security_outlined,
                            'Bảo mật',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SecurityPage(),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(
                            Icons.language_outlined,
                            'Ngôn ngữ',
                            trailing: 'Tiếng Việt (VN)',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => const LanguageSettingsPage(),
                                ),
                              );
                            },
                          ),
                          // _buildProfileTile(
                          //   Icons.remove_red_eye_outlined,
                          //   'Chế độ tối',
                          // ),
                          _buildProfileTile(
                            Icons.receipt_long_outlined,
                            'Điều khoản & Điều kiện',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  // SỬA DỤNG TRANG MỚI
                                  builder:
                                      (context) => const TermsConditionPage(),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(
                            Icons.help_outline,
                            'Trung tâm Trợ giúp',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  // SỬA DỤNG TRANG MỚI
                                  builder: (context) => const HelpCenterPage(),
                                ),
                              );
                            },
                          ),
                          _buildProfileTile(Icons.mail_outline, 'Mời bạn bè'),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileTile(
    IconData icon,
    String title, {
    String? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        leading: Icon(icon, color: Colors.black87, size: 28.sp),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(
                  color: Color(0xFF2196F3),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            SizedBox(width: 12.w),
            Icon(
              Icons.arrow_forward_ios,
              size: 18.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
        onTap: onTap,
        dense: false,
        minVerticalPadding: 0,
        visualDensity: const VisualDensity(horizontal: 0, vertical: 0),
      ),
    );
  }
}
