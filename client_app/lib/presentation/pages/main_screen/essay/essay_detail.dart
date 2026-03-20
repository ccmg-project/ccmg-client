import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/essay.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EssayDetailPage extends ConsumerStatefulWidget {
  final EssayModel essay;

  const EssayDetailPage({super.key, required this.essay});

  @override
  ConsumerState<EssayDetailPage> createState() =>
      _EssayDetailPageState();
}

class _EssayDetailPageState
    extends ConsumerState<EssayDetailPage> {
  @override
  Widget build(BuildContext context) {
    final keywords = widget.essay.keywords ?? [];

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: AppColor.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: AppColor.textpriCol),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Chi tiết câu hỏi",
          style: TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding:
                  EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  /// --- CONTENT ---
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius:
                          BorderRadius.circular(15.r),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.essay.category
                              .toUpperCase(),
                          style: TextStyle(
                            color: AppColor
                                .buttonprimaryCol,
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          widget.essay.content,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColor.textpriCol,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 25.h),

                  /// --- TITLE ---
                  Text(
                    "DANH SÁCH Ý CHÍNH",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColor.textSecondCol,
                      fontSize: 16.sp,
                      letterSpacing: 1.1,
                    ),
                  ),

                  SizedBox(height: 10.h),

                  /// --- KEYWORDS ---
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius:
                          BorderRadius.circular(15.r),
                      border: Border.all(
                        color: AppColor.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: keywords.map((key) {
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom: 12.h),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                "• ",
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: AppColor
                                      .buttonprimaryCol,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  key,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColor
                                        .textpriCol,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),

          /// --- BUTTON ---
          Padding(
            padding: EdgeInsets.all(16.w),
            child: SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      AppColor.buttonprimaryCol,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12.r),
                  ),
                ),
                child: const Text(
                  "XÁC NHẬN HỌC XONG",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}