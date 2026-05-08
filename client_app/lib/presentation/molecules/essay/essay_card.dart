import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/essay/domain/entities/essay_entity.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/localization/app_translation.dart';

class EssayCard extends ConsumerWidget {
  final List<EssayPrompt> list;
  final int index;

  const EssayCard({
    super.key,
    required this.list,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = list[index];
    final displayIndex = index + 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
            'essayList': list,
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
                      color: const Color(0xFFD0DEE8),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      "$displayIndex",
                      style: TextStyle(
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: item.category == "CO_SO" 
                          ? const Color(0xFFE0F2FE) 
                          : const Color(0xFFF5E6FF),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: item.category == "CO_SO" 
                            ? const Color(0xFF0369A1).withOpacity(0.2) 
                            : const Color(0xFF9333EA).withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      item.category == "CO_SO" ? "basic".tr(ref).toUpperCase() : "professional".tr(ref).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: item.category == "CO_SO" 
                            ? const Color(0xFF0369A1) 
                            : const Color(0xFF9333EA),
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
                style: TextStyle(
                  fontSize: 15.sp,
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
