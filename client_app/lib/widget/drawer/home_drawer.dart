import 'dart:ui';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/auth/signin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import 'package:client_app/presentation/pages/main_screen/comingsoon/coming_soon_page.dart';
import 'package:client_app/core/localization/app_translation.dart';

enum DrawerItem { home, flashcard, dictionary, examhistory, logout }

class HomeDrawer extends ConsumerStatefulWidget {
  final bool loading;
  final VoidCallback onClose;
  final Function(DrawerItem) onItemSelected;

  const HomeDrawer({
    super.key,
    required this.loading,
    required this.onClose,
    required this.onItemSelected,
  });

  @override
  ConsumerState<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends ConsumerState<HomeDrawer> {
  DrawerItem _currentItem = DrawerItem.home; // Track active item

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await ref.read(logoutUseCaseProvider).execute();
      if (!mounted) return;
      ref.invalidate(userProfileProvider);
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SigninPage()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    }
  }

  void _onItemTap(DrawerItem item) {
    setState(() => _currentItem = item);
    widget.onItemSelected(item);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(color: Color(0xFFF9FAFC)),
        child: Stack(
          children: [
            // Decorative faded circle top right
            Positioned(
              top: -100,
              right: -50,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.buttonprimaryCol.withValues(alpha: 0.03),
                ),
              ),
            ),
            Positioned(
              top:
                  MediaQuery.of(context).padding.top +
                  10, // Cách mép trên (tính cả tai thỏ)
              left: 16.w,
              child: IconButton(
                onPressed: () {
                  // Nếu đây là Drawer tùy chỉnh, bạn gọi hàm onClose()
                  // Nếu đây là một Page bình thường, dùng Navigator.pop(context)
                  widget.onClose();
                },
                icon: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    // color: Colors.white,
                    shape: BoxShape.circle,
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.black.withValues(alpha: 0.05),
                    //     blurRadius: 8,
                    //     offset: const Offset(0, 2),
                    //   ),
                    // ],
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColor.buttonprimaryCol,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24.0,
                  horizontal: 20.0,
                ),
                child: Column(
                  children: [
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.avatarCircleBackground
                                    .withValues(alpha: 0.1), // Màu bóng đổ
                                blurRadius: 10, // Độ nhòe của bóng
                                spreadRadius: 2, // Độ lan rộng của bóng
                                offset: Offset(0, 4), // Vị trí bóng (x, y)
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 30.r,
                            backgroundColor: AppColor.avatarCircleBackground,
                            child: Icon(
                              Icons.person,
                              color: AppColor.buttonprimaryCol,
                              size: 30,
                            ),
                          ),
                        ),
                        SizedBox(width: 18.h),
                        Consumer(
                          builder: (context, ref, _) {
                            final userState = ref.watch(userProfileProvider);
                            final displayName = userState.when(
                              data: (user) => user?.name ?? 'Guest',
                              loading: () => '...',
                              error: (_, __) => 'Guest',
                            );
                            return Text(
                              'Hi, $displayName',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textDrawer,
                              ),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 30.h),

                    // --- Mục chức năng chính ---
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            _buildDrawerItem(
                              context,
                              icon: Icons.home_rounded,
                              title: "home".tr(ref),
                              subtitle: "home".tr(ref),
                              gradient: [Colors.greenAccent, Colors.teal],
                              onTap: () {
                                widget.onItemSelected(DrawerItem.home);
                                // onClose();
                              },
                            ),

                            _buildDrawerItem(
                              context,
                              icon: Icons.style_rounded,
                              title: "flashcard".tr(ref),
                              subtitle: "flashcard".tr(ref),
                              gradient: [
                                Colors.lightBlueAccent,
                                Colors.blueAccent,
                              ],
                              onTap: () {
                                // widget.onItemSelected(DrawerItem.flashcard);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ComingSoonPage()),
                                );
                                // onClose();
                              },
                            ),

                            _buildDrawerItem(
                              context,
                              icon: Icons.menu_book_rounded,
                              title: "dictionary".tr(ref),
                              subtitle: "dictionary".tr(ref),
                              gradient: [Colors.greenAccent, Colors.teal],
                              onTap: () {
                                // widget.onItemSelected(DrawerItem.dictionary);
                                // onClose();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ComingSoonPage()),
                                );
                              },
                            ),

                            _buildDrawerItem(
                              context,
                              icon: Icons.style_rounded,
                              title: "exam_history".tr(ref),
                              subtitle: "exam_history".tr(ref),
                              gradient: [
                                Colors.lightBlueAccent,
                                Colors.blueAccent,
                              ],
                              onTap: () {
                                widget.onItemSelected(DrawerItem.examhistory);
                                // onClose();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    // --- Logout ---
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            widget.onItemSelected(DrawerItem.logout);
                            widget.onClose();
                          },
                          child: Container(
                            // width: double.infinity,
                            height: 50.h,
                            padding: EdgeInsets.symmetric(
                              // vertical: 14.h,
                              horizontal: 16.w,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: InkWell(
                              onTap: () {
                                _handleLogout(context);
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.logout, color: Colors.red),
                                  SizedBox(width: 10.w),
                                  Text(
                                    "logout".tr(ref),
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 30.h),
                        Text(
                          "${'version'.tr(ref)} 1.0.0",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            color: isSelected
                ? AppColor.buttonprimaryCol.withValues(alpha: 0.1)
                : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.buttonprimaryCol.withValues(alpha: 0.15)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(icon, color: Color(0xff9CA3AF), size: 36.sp),
                    ),
                    // SizedBox(height: 8.h),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? AppColor.buttonprimaryCol
                            : const Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required DrawerItem item,
    required IconData icon,
    required String title,
    required bool isActive,
  }) {
    final color = isActive
        ? AppColor.buttonprimaryCol
        : const Color(0xFF8A94A6);
    final bg = isActive
        ? AppColor.buttonprimaryCol.withValues(alpha: 0.08)
        : Colors.transparent;
    final fontWeight = isActive ? FontWeight.w700 : FontWeight.w500;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onItemTap(item),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22.sp),
              SizedBox(width: 14.w),
              Text(
                title,
                style: TextStyle(
                  color: isActive
                      ? const Color(0xFF2D3142)
                      : const Color(0xFF6E7191),
                  fontSize: 16.sp,
                  fontWeight: fontWeight,
                ),
              ),
              const Spacer(),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColor.buttonprimaryCol,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryLink(IconData icon, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: Colors.grey.shade400),
          SizedBox(width: 14.w),
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
