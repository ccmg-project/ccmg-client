import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/tokens/app_color.dart';
import '../../../core/tokens/app_typography.dart';
import '../../../core/tokens/app_shadow.dart';

class AppBottomNavItem {
  final String title;
  final String svgPath;
  final String? activeSvgPath;
  const AppBottomNavItem({
    required this.title,
    required this.svgPath,
    this.activeSvgPath,
  });
}

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final List<AppBottomNavItem> items;
  final ValueChanged<int> onTap;
  final bool isVisible;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Container(
      // Áp dụng đổ bóng và border từ Design System
      decoration: const BoxDecoration(
        color: AppColor.bottomNavBackground,
        boxShadow: AppShadow.bottomNav,
        border: Border(
          top: BorderSide(color: AppColor.bottomNavBorder, width: 1),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        // Cấu hình Style từ Tokens
        backgroundColor: AppColor.bottomNavBackground,
        elevation: 0, // Tắt elevation mặc định vì đã dùng BoxDecoration shadow
        selectedItemColor: AppColor.bottomNavSelectedIcon,
        unselectedItemColor: AppColor.bottomNavUnselectedIcon,
        selectedLabelStyle: AppTypography.bottomNavLabel.copyWith(
          color: AppColor.bottomNavSelectedLabel,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTypography.bottomNavLabel,

        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,

        items: List.generate(items.length, (i) {
          final item = items[i];

          return BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SvgPicture.asset(
                item.svgPath,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColor.bottomNavUnselectedIcon,
                  BlendMode.srcIn,
                ),
              ),
            ),
            activeIcon: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: item.activeSvgPath != null
                  ? SvgPicture.asset(
                      item.activeSvgPath!,
                      width: 24,
                      height: 24,
                    )
                  : SvgPicture.asset(
                      item.svgPath,
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        AppColor.bottomNavSelectedIcon,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
            label: item.title,
          );
        }),
      ),
    );
  }
}
