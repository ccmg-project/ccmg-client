import 'dart:ui';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/auth.controller.dart';
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/views/intro/signin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

enum DrawerItem { home, flashcard, dictionary, logout }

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
  final _userCtrl = UserController();
  String _displayName = '';
  bool _loading = true;
  DrawerItem _currentItem = DrawerItem.home; // Track active item

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final name = await _userCtrl.getDisplayName();
    if (!mounted) return;
    setState(() {
      _displayName = (name ?? 'Guest').trim();
      _loading = false;
    });
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await ref.read(authControllerProvider).signOut();
      if (!mounted) return;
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

            SafeArea(
              child: Column(
                children: [
                  SizedBox(height: 15.h), // Align with Rotate Button (top:20)
                  // --- User Profile ---
                  Padding(
                    // Changed padding to be symmetric for full screen
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Avatar with ring
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColor.buttonprimaryCol.withValues(
                                alpha: 0.1,
                              ),
                              width: 3,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 28.r,
                            backgroundColor: Colors.white,
                            backgroundImage: const AssetImage(
                              'assets/images/user_avatar.png',
                            ), // Placeholder or Initials
                            child: const Icon(
                              Iconsax.user,
                              color: AppColor.buttonprimaryCol,
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _loading
                                    ? '...'
                                    : _displayName.isEmpty
                                    ? 'Xin chào'
                                    : _displayName,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D3142),
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.buttonprimaryCol.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "Standard Member",
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: AppColor.buttonprimaryCol,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // ABSOLUTE NEW: Close Button for Full Screen Mode
                        IconButton(
                          onPressed: widget.onClose,
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 40.h),

                  // --- Menu Items ---
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMenuItem(
                            item: DrawerItem.home,
                            icon: Iconsax
                                .home_2, // Filled variance looks better active? No, stick to outline
                            title: "Trang chủ",
                            isActive: _currentItem == DrawerItem.home,
                          ),
                          SizedBox(height: 8.h),
                          _buildMenuItem(
                            item: DrawerItem.flashcard,
                            icon: Iconsax.flash_1,
                            title: "Flashcards",
                            isActive: _currentItem == DrawerItem.flashcard,
                          ),
                          SizedBox(height: 8.h),
                          _buildMenuItem(
                            item: DrawerItem.dictionary,
                            icon: Iconsax.book_1,
                            title: "Từ điển",
                            isActive: _currentItem == DrawerItem.dictionary,
                          ),

                          const Spacer(),

                          // Settings Link (Secondary)
                          _buildSecondaryLink(
                            Iconsax.setting_2,
                            "Cài đặt & riêng tư",
                          ),
                          _buildSecondaryLink(
                            Iconsax.info_circle,
                            "Trợ giúp & hỗ trợ",
                          ),
                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
                  ),

                  // --- Bottom Section ---
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      24.w,
                      20.h,
                      24.w,
                      20.h + MediaQuery.of(context).padding.bottom,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          offset: const Offset(0, -5),
                          blurRadius: 20,
                        ),
                      ],
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Exam Card
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FA),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40.w,
                                height: 40.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Iconsax.calendar5,
                                  color: AppColor.buttonprimaryCol,
                                  size: 20,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Kỳ thi sắp tới",
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      "Tháng 12/2024",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2D3142),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Logout Button
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () {
                              _handleLogout(context);
                              widget.onClose();
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFFFF2F2),
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Iconsax.logout,
                                  color: Color(0xFFFF4B55),
                                  size: 20,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Đăng xuất",
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFF4B55),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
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
