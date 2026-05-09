import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../logic/bookmark/providers/bookmark_provider.dart';
import 'bookmark_question_review_page.dart';

class BookmarkQuestionPage extends ConsumerWidget {
  const BookmarkQuestionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(getMyBookmarksProvider);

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
        title: Text("Ngân hàng câu đánh dấu", style: TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 18.sp)),
      ),
      body: asyncData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Lỗi: $err')),
        data: (questions) {
          final totalCount = questions.length;
          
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
                      Text("Tổng số câu đã đánh dấu", style: TextStyle(color: Colors.white70, fontSize: 14.sp)),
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
                            Text("Ôn lại toàn bộ các câu hỏi quan trọng mà bạn đã đánh dấu trong lúc làm bài.",
                                style: TextStyle(color: AppColor.textSecondary, fontSize: 12.sp)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  height: 60.h,
                  child: ElevatedButton(
                    onPressed: totalCount > 0 ? () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarkQuestionReviewPage()));
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.brandPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text("Bắt đầu ôn tập", style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
