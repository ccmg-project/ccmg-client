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

import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visibility_detector/visibility_detector.dart'; // THƯ VIỆN MỚI CẦN THIẾT

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // --- SHOWCASE KEYS ---
  final GlobalKey _updateProfileKey = GlobalKey();
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _helpKey = GlobalKey();
  
  // Cờ đánh dấu để tour không bị gọi lặp lại nhiều lần
  bool _tourStarted = false;

  // --- HÀM KIỂM TRA VÀ HIỂN THỊ TOUR GUIDE ---
  Future<void> _checkAndShowTour(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    bool hasSeenProfileTour = prefs.getBool('hasSeenProfileTour') ?? false;

    if (!hasSeenProfileTour) {
      if (context.mounted) {
        ShowCaseWidget.of(context).startShowCase([_updateProfileKey, _settingsKey, _helpKey]);
        await prefs.setBool('hasSeenProfileTour', true);
      }
    }
  }

  // --- GIAO DIỆN CUSTOM TOOLTIP ---
  Widget _buildCustomTooltip(BuildContext context, String title, String description, int currentStep, int totalSteps) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title, 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp, color: const Color(0xFF1E293B))
              ),
              InkWell(
                onTap: () => ShowCaseWidget.of(context).dismiss(),
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                  child: Icon(Icons.close, color: Colors.grey.shade600, size: 18.sp),
                ),
              )
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            description, 
            style: TextStyle(color: Colors.grey.shade700, fontSize: 14.sp, height: 1.5)
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Bước $currentStep trên $totalSteps", style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp)),
              Row(
                children: [
                  if (currentStep > 1)
                    OutlinedButton(
                      onPressed: () => ShowCaseWidget.of(context).previous(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        minimumSize: Size(0, 36.h),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                      ),
                      child: Text("Quay lại", style: TextStyle(color: Colors.grey.shade700, fontSize: 13.sp)),
                    ),
                  if (currentStep > 1) SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: () {
                      if (currentStep == totalSteps) {
                         ShowCaseWidget.of(context).dismiss();
                      } else {
                         ShowCaseWidget.of(context).next();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A), 
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      minimumSize: Size(0, 36.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                      elevation: 0,
                    ),
                    child: Text(
                      currentStep == totalSteps ? "Hoàn thành" : "Tiếp tục", 
                      style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.bold)
                    ),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildShowcaseWrapper({
    required GlobalKey key,
    required String title,
    required String description,
    required int step,
    required int totalSteps,
    required Widget child,
  }) {
    return Builder(
      builder: (context) {
        return Showcase.withWidget(
          key: key,
          targetPadding: const EdgeInsets.all(4),
          targetShapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          container: _buildCustomTooltip(context, title, description, step, totalSteps),
          child: child,
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return ShowCaseWidget(
      builder: (innerContext) {
        // --- CHỈ CHẠY TOUR KHI TAB NÀY HIỂN THỊ TRÊN MÀN HÌNH ---
        return VisibilityDetector(
          key: const Key('profile-page-visibility'),
          onVisibilityChanged: (info) {
            // Khi tab hiển thị đủ 100% diện tích và tour chưa chạy
            if (info.visibleFraction == 1.0 && !_tourStarted) {
              _tourStarted = true;
              // Chờ 300ms cho mượt rồi mới bung hướng dẫn
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  _checkAndShowTour(innerContext);
                }
              });
            }
          },
          child: Scaffold(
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
                String userName = 'User';
                String email = user?.email ?? '';
                String initial = '';

                UserModel? userModel;
                if (snapshot.hasData &&
                    snapshot.data != null &&
                    snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  if (uid != null) data['uid'] = uid;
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

                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 30.h),
                  child: Column(
                    children: [
                      SizedBox(height: 15.h),

                      // Avatar
                      Center(
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: CircleAvatar(
                            radius: 70.r,
                            backgroundColor: AppColor.avatarCircleBackground,
                            child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 70.sp, 
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF4A657A), 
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
                        child: _buildShowcaseWrapper(
                          key: _updateProfileKey,
                          step: 1,
                          totalSteps: 3,
                          title: "Cập nhật hồ sơ",
                          description: "Nhấn vào đây để thay đổi thông tin cá nhân và ảnh đại diện của bạn.",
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
                                color: const Color(0xFFDCE6F1), 
                                borderRadius: BorderRadius.circular(30.r),
                              ),
                              child: Text(
                                "Cập nhật thông tin",
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.gray900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Danh sách chức năng
                      Column(
                        children: [
                          _buildShowcaseWrapper(
                            key: _settingsKey,
                            step: 2,
                            totalSteps: 3,
                            title: "Cài đặt chung",
                            description: "Quản lý bảo mật, đổi mật khẩu và tùy chỉnh các thiết lập ứng dụng.",
                            child: ProfileTile(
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

                          _buildShowcaseWrapper(
                            key: _helpKey,
                            step: 3,
                            totalSteps: 3,
                            title: "Hỗ trợ 24/7",
                            description: "Nếu có bất kỳ thắc mắc nào, hãy liên hệ với đội ngũ CSKH để được giải đáp.",
                            child: ProfileTile(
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
                          ),
                          ProfileTile(
                              icon: Icons.group,
                              title: 'Mời bạn bè'
                          ),
                          ProfileTile(
                              icon: Icons.lightbulb_rounded,
                              title: 'Đóng góp ý kiến'
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      }
    );
  }
}