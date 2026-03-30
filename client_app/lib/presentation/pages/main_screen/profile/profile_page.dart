import 'package:client_app/logic/models/user.model.dart';
import 'package:client_app/presentation/pages/main_screen/profile/edit_profile/edit_profile.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/profile/setting/setting.dart';
import 'package:client_app/presentation/pages/main_screen/profile/language/language.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../intro/terms_condition_page.dart';
import 'helpcenter/helpcenter.dart';
import '../../../molecules/profile/profile_menu_item.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return Scaffold(
      backgroundColor: AppColor.appBackground,

      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "Tài khoản",
            style: TextStyle(
              fontSize: 25.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: uid != null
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

          return ListView(
            padding: EdgeInsets.only(bottom: 30.h),
            children: [
              SizedBox(height: 15.h),

              // Avatar
              Center(
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: CircleAvatar(
                    radius: 70.r,
                    backgroundColor: AppColor.avatarCircleBackground,//const Color(0xFFDCE6F1), // Màu xanh nhạt
                    // child: Icon(
                    //   Icons.person_outline,
                    //   size: 70.sp,
                    //   color: const Color(0xFF4A657A), // Màu xanh đậm
                    // ),
                    child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 70.sp, // Bạn có thể chỉnh lại size cho vừa vặn với hình tròn
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A657A), // Màu chữ giống màu icon cũ
                        ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Tên người dùng
              Center(
                child: Text(
                  userName,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),

              SizedBox(height: 12.h),

              // Nút "Cập nhật thông tin"
              Center(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfilePage(user: userModel),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(30.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE6F1), // Nền xanh xám nhạt
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Text(
                      "Cập nhật thông tin",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        // color: const Color(0xFF1E293B),
                        color: AppColor.gray900,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),

              // Danh sách chức năng
              Column(
                children: [
                  // ProfileTile(
                  //   icon: Icons.person_outline,
                  //   title: 'Chỉnh sửa tài khoản',
                  //   onTap: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (context) =>
                  //             EditProfilePage(user: userModel),
                  //       ),
                  //     );
                  //   },
                  // ),
                  ProfileTile(
                    icon: Icons.settings_rounded,
                    title: 'Cài đặt',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GeneralSettingsPage(),
                        ),
                      );
                    },
                  ),

                  ProfileTile(
                    icon: Icons.translate,
                    title: 'Ngôn ngữ',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LanguageSettingsPage(),
                        ),
                      );
                    },
                  ),
                  ProfileTile(
                    icon: Icons.description,
                    title: 'Điều khoản sử dụng',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsConditionPage(),
                        ),
                      );
                    },
                  ),
                  ProfileTile(
                    icon: Icons.headset,
                    title: 'Chăm sóc khách hàng',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HelpCenterPage(),
                        ),
                      );
                    },
                  ),
                  ProfileTile(
                      icon: Icons.group,
                      title: 'Mời bạn bè'
                  ),ProfileTile(
                      icon: Icons.lightbulb_rounded,
                      title: 'Đóng góp ý kiến'
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
