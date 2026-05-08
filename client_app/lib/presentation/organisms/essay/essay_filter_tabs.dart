import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:client_app/logic/essay/domain/entities/essay_entity.dart';
import 'package:client_app/core/localization/app_translation.dart';

class EssayFilterTabs extends ConsumerWidget {
  const EssayFilterTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(essayProvider);

    return Row(
      children: [
        _tabButton(context, ref, "basic".tr(ref), EssayCategory.basic, state.currentCategory),
        _tabButton(context, ref, "professional".tr(ref), EssayCategory.professional, state.currentCategory),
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
          ref.read(essayProvider.notifier).applySearch("");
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
            style: AppTypography.bodyMd.copyWith(
              color: isSelected ? AppColor.buttonprimaryCol : AppColor.gray500,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
