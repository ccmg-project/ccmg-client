import 'package:client_app/presentation/molecules/tab_item.dart';
import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';

class TabBarWidget extends StatelessWidget {
  final List<TabItemModel> tabs;
  final String activeTab;
  final Function(String) onTabChange;
  final bool sticky;

  const TabBarWidget({
    super.key,
    required this.tabs,
    required this.activeTab,
    required this.onTabChange,
    this.sticky = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColor.backgroundPrimary, // #FFFFFF
        border: Border(
          bottom: BorderSide(
            color: AppColor.gray200, // #E5E7EB gần nhất
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isActive = tab.key == activeTab;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChange(tab.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    // Label
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? AppColor
                                  .brandInteractive // #7A9AB5
                            : AppColor.gray400, // #9CA3AF gần nhất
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
                            color: AppColor.brandInteractive,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
