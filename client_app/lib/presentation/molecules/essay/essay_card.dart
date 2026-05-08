import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/logic/essay/domain/entities/essay_entity.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:client_app/core/localization/app_translation.dart';

class EssayCard extends ConsumerWidget {
  final int index;

  const EssayCard({
    super.key,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(essayProvider).filteredList;
    if (index >= list.length) return const SizedBox.shrink();
    
    final item = list[index];
    final displayIndex = index + 1;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: AppColor.gray900.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          RouteName.essayDetail,
          arguments: {
            'initialIndex': index,
          },
        ),
        borderRadius: BorderRadius.circular(15.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 32.w,
                    height: 32.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColor.examCircleBlueGray,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      "$displayIndex",
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColor.gray800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: item.category == EssayCategory.basic 
                          ? AppColor.categoryBasicBackground 
                          : AppColor.categoryProfessionalBackground,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: item.category == EssayCategory.basic 
                            ? AppColor.categoryBasicBorder 
                            : AppColor.categoryProfessionalBorder,
                      ),
                    ),
                    child: Text(
                      item.category == EssayCategory.basic ? "basic".tr(ref).toUpperCase() : "professional".tr(ref).toUpperCase(),
                      style: AppTypography.bodySm.copyWith(
                        color: item.category == EssayCategory.basic 
                            ? AppColor.categoryBasicText 
                            : AppColor.categoryProfessionalText,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                item.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColor.textpriCol,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
