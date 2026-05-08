import 'package:flutter/material.dart';
import '../../core/tokens/app_color.dart'; // Đảm bảo đúng đường dẫn file của bạn

class AppTabbar extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AppTabbar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        // Dùng gray100 hoặc gray200 cho nền thanh tab
        color: AppColor.gray100,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final isSelected = selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  // Khi chọn thì dùng màu trắng của Card hoặc Background
                  color: isSelected ? AppColor.cardBackground : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: AppColor.gray900.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    items[index],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      // TextPrimary cho mục được chọn, Gray500 cho mục chưa chọn
                      color: isSelected ? AppColor.brandPrimary : AppColor.gray500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
