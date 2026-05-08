import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:client_app/core/localization/app_translation.dart';

class EssayFilterTabs extends ConsumerWidget {
  final TextEditingController searchController;

  const EssayFilterTabs({
    super.key,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(essayProvider);

    return Row(
      children: [
        _tabButton(context, ref, "basic".tr(ref), "CO_SO", state.currentCategory),
        _tabButton(context, ref, "professional".tr(ref), "CHUYEN_MON", state.currentCategory),
      ],
    );
  }

  Widget _tabButton(
    BuildContext context,
    WidgetRef ref,
    String label,
    String categoryValue,
    String currentCategory,
  ) {
    bool isSelected = currentCategory == categoryValue;

    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(essayProvider.notifier).setCategory(categoryValue);
          searchController.clear();
        },
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColor.buttonprimaryCol : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColor.buttonprimaryCol : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14.sp,
            ),
          ),
        ),
      ),
    );
  }
}
