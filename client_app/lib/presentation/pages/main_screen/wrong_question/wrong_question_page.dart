import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../logic/wrong_question/providers/wrong_question_provider.dart';
import 'wrong_question_review_page.dart';

class WrongQuestionPage extends ConsumerWidget {
  const WrongQuestionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(getTotalWrongCountProvider);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Ngân hàng câu sai", style: TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 18.sp)),
        // actions: [
        //   IconButton(icon: const Icon(Icons.more_horiz, color: Colors.black), onPressed: () {}),
        //   IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        // ],
      ),
      body: countAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (totalCount) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                // Card xanh dương
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColor.brandPrimary, AppColor.buttonPrimary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Tổng số câu cần ôn", style: TextStyle(color: Colors.white70, fontSize: 14.sp)),
                      SizedBox(height: 8.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text("$totalCount", style: TextStyle(color: Colors.white, fontSize: 40.sp, fontWeight: FontWeight.bold)),
                          SizedBox(width: 8.w),
                          Text("câu hỏi", style: TextStyle(color: Colors.white70, fontSize: 14.sp)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Tiêu đề
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Gợi ý ôn tập", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Xác nhận"),
                            content: const Text("Bạn có chắc chắn muốn xóa toàn bộ câu sai?"),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
                              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Xóa", style: TextStyle(color: Colors.red))),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          try {
                            final usecase = ref.read(clearAllWrongQuestionsProvider);
                            await usecase.call();
                            ref.invalidate(getTotalWrongCountProvider);
                            ref.invalidate(getAllWrongQuestionsProvider);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                          }
                        }
                      },
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: AppColor.statusErrorFill, size: 18.sp),
                          SizedBox(width: 4.w),
                          Text("Xóa tất cả", style: TextStyle(color: AppColor.statusErrorFill, fontSize: 14.sp)),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                // Card Trắng
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(color: AppColor.backgroundSecondary, borderRadius: BorderRadius.circular(12.r)),
                        child: const Icon(Icons.play_circle_outline, color: AppColor.buttonPrimary),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Luyện tập ngay", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp)),
                            SizedBox(height: 4.h),
                            Text("Ôn lại toàn bộ các câu sai trong ngân hàng. Làm đúng sẽ tự động xóa khỏi danh sách.",
                                style: TextStyle(color: AppColor.textSecondary, fontSize: 12.sp)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                // const Spacer(),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  height: 60.h,
                  child: ElevatedButton(
                    onPressed: totalCount > 0 ? () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const WrongQuestionReviewPage()));
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.brandPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text("Bắt đầu ôn tập", style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
                // SizedBox(height: 24.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
