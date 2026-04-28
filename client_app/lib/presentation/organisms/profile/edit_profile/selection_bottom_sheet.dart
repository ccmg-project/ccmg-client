import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/tokens/app_radius.dart';
class SelectionBottomSheet {
  static void show(
      BuildContext context, {
        required List<Map<String, dynamic>> items,
        required Function(String) onSelect,
      }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildBottomSheetContainer(context,items, onSelect),
    );
  }

  static Widget _buildBottomSheetContainer(
      BuildContext context,
      List<Map<String, dynamic>> items,
      Function(String) onSelect,
      ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray400.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColor.gray300,
                borderRadius: BorderRadius.circular(AppRadius.sm.r),
              ),
            ),
            ...items.map(
                  (item) => _buildBottomSheetTile(
                item['label'],
                item['icon'],
                    () {
                  onSelect(item['label']);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildBottomSheetTile(
      String label,
      IconData icon,
      VoidCallback onTap,
      ) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 4.h),
      leading: Icon(icon, color: AppColor.primaryBlue, size: 24),
      title: Text(
        label,
        style: AppTypography.inputText,
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColor.gray400,
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        side: const BorderSide(color: AppColor.gray100),
      ),
      tileColor: Colors.transparent,
    );
  }
}
