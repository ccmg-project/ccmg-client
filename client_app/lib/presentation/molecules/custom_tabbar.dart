import 'package:client_app/presentation/molecules/tab_item.dart';
import 'package:flutter/material.dart';
import '../../core/tokens/app_color.dart';
import '../../core/tokens/app_radius.dart';

class CustomTabBar extends StatelessWidget {
  final List<TabItemModel> tabs;
  final String activeTab;
  final ValueChanged<String> onTabChange;
  final bool sticky;

  const CustomTabBar({
    super.key,
    required this.tabs,
    required this.activeTab,
    required this.onTabChange,
    this.sticky = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget tabBar = Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColor.backgroundPrimary, // #FFFFFF
        border: Border(
          bottom: BorderSide(
            color: AppColor.gray200, // Thay cho #E5E7EB
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: tabs.map((tab) => _buildTabItem(tab)).toList(),
      ),
    );

    if (sticky) {
      return SliverPersistentHeader(
        pinned: true,
        delegate: _StickyTabBarDelegate(child: tabBar),
      );
    }

    return tabBar;
  }

  Widget _buildTabItem(TabItemModel tab) {
    final bool isActive = activeTab == tab.key;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTabChange(tab.key),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12), // padding: 12px 0
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Tab Label
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? AppColor.brandInteractive // #7A9AB5
                      : AppColor.gray400, // #9CA3AF (Tương đương gray400 trong hệ của bạn)
                ),
              ),
              // Active Indicator
              if (isActive)
                Positioned(
                  bottom: 0,
                  left: 16,
                  right: 16,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColor.brandInteractive, // #7A9AB5
                      borderRadius: BorderRadius.circular(AppRadius.full), // 9999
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

// Delegate dành cho trường hợp sticky = true
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _StickyTabBarDelegate({required this.child});

  @override
  double get minExtent => 48.0; // Chiều cao ước tính của TabBar
  @override
  double get maxExtent => 48.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) => false;
}