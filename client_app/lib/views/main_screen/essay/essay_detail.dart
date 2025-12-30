import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../models/essay.model.dart';
import '../../../controllers/essay.controller.dart';
import '../../../config/themes/app_color.dart';

class EssayDetailPage extends ConsumerStatefulWidget {
  final EssayModel essay;
  const EssayDetailPage({super.key, required this.essay});

  @override
  ConsumerState<EssayDetailPage> createState() => _EssayDetailPageState();
}

class _EssayDetailPageState extends ConsumerState<EssayDetailPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(essayProvider);
    final notifier = ref.read(essayProvider.notifier);

    // COMMENT LẠI TIẾN TRÌNH
    // final progress = notifier.getProgress(widget.essay.id, widget.essay.keywords.length);
    // final isDone = progress == 1.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColor.textpriCol),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Câu số ${widget.essay.rawIndex}",
          style: const TextStyle(color: AppColor.textpriCol, fontWeight: FontWeight.bold),
        ),
        actions: [
          // COMMENT PERCENT (%) TRÊN APPBAR
          /*
          Container(
            margin: EdgeInsets.only(right: 16.w),
            alignment: Alignment.center,
            child: Text(
              "${(progress * 100).toInt()}%",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: isDone ? AppColor.buttomSecondCol : AppColor.buttonprimaryCol
              ),
            ),
          )
          */
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColor.buttonprimaryCol.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.essay.category.toUpperCase(),
                          style: TextStyle(
                            color: AppColor.buttonprimaryCol,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp,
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
                  /*
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Mức độ hoàn thành",
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.textpriCol)),
                      Text(
                        isDone ? "Đã thuộc lòng ✨" : "Chọn các ý bạn nhớ",
                        style: TextStyle(fontSize: 12.sp, color: isDone ? AppColor.buttomSecondCol : Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12.h,
                      backgroundColor: Colors.grey[100],
                      valueColor: AlwaysStoppedAnimation<Color>(
                          isDone ? AppColor.buttomSecondCol : AppColor.buttonprimaryCol
                      ),
                    ),
                  ),
                  SizedBox(height: 25.h),
                  */

                  Text(
                    "DANH SÁCH Ý CHÍNH",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                        fontSize: 12.sp,
                        letterSpacing: 1.1
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: widget.essay.keywords.asMap().entries.map((entry) {
                        int idx = entry.key;
                        String key = entry.value;
                        final isSelected = state.userProgress[widget.essay.id]?.contains(key) ?? false;

                        return Column(
                          children: [
                            InkWell(
                              onTap: () => notifier.toggleKeyword(widget.essay.id, key),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        key,
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          color: isSelected ? AppColor.buttomSecondCol : AppColor.textpriCol,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Gạch ngang chia các ý bên trong ô (trừ ý cuối cùng)
                            if (idx < widget.essay.keywords.length - 1)
                              Divider(height: 1, color: Colors.grey[200], indent: 50.w),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),

          // NÚT HOÀN THÀNH (Có thể hiện luôn hoặc để ẩn tùy bạn)
          Padding(
            padding: EdgeInsets.all(16.w),
            child: SizedBox(
              width: double.infinity,
              height: 52.h,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.buttonprimaryCol,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: const Text(
                  "XÁC NHẬN HỌC XONG",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}