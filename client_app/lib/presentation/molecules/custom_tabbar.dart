import 'package:client_app/presentation/molecules/tab_item.dart';
import 'package:flutter/material.dart';
import '../../core/tokens/app_color.dart';
import '../../core/tokens/app_radius.dart';

class CustomTabBar extends StatelessWidget {
  final List<TabItemModel> tabs;
  final String activeTab;
  final ValueChanged<String> onTabChange;

  const CustomTabBar({
    super.key,
    required this.tabs,
    required this.activeTab,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColor.backgroundPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) => _buildTabItem(tab)).toList(),
        ),
      )
    );
  }

  Widget _buildTabItem(TabItemModel tab) {
    final bool isActive = activeTab == tab.key;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4), // spacing giữa button
        child: GestureDetector(
          onTap: () => onTabChange(tab.key),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColor.gray200 // 👈 nền xám khi active
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            alignment: Alignment.center,
            child: Text(
              tab.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? AppColor.brandInteractive
                    : AppColor.gray400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
