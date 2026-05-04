import 'package:flutter/material.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'course_theory_page.dart';

class CourseDetailPage extends StatelessWidget {
  final dynamic courseData;
  final int courseIndex;

  const CourseDetailPage({Key? key, required this.courseData, required this.courseIndex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColor.textPrimary), onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Text('Chuyên đề ${courseIndex + 1}', style: const TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Image
          Container(
            height: 200,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // 1. Thêm khoảng cách 2 bên và trên dưới
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20), // 2. Bo góc cho hình ảnh
              image: DecorationImage(
                image: NetworkImage(courseData['thumbnail'] ?? ''),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20), // 3. Cần bo góc cả lớp phủ gradient để không bị lem viền
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.9), Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.all(16),
              alignment: Alignment.bottomLeft,
              child: Text(
                courseData['title'] ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20, // Có thể tăng size chữ lên một chút cho giống thiết kế
                  fontWeight: FontWeight.bold,
                  height: 1.3, // Thêm line height để các dòng chữ không bị dính vào nhau
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text('LỰA CHỌN PHẦN HỌC', style: TextStyle(color: AppColor.textDisabled, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.2)),
          ),
          const SizedBox(height: 12),
          // Các Button Option
          _buildOptionCard(
              context,
              icon: Icons.menu_book,
              title: 'Bài học lý thuyết',
              subtitle: 'Học tập các quy định pháp luật chi tiết',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => CourseTheoryPage(courseData: courseData, courseIndex: courseIndex)));
              }
          ),
          _buildOptionCard(
              context,
              icon: Icons.chat_bubble_outline,
              title: 'Luyện tập trắc nghiệm',
              subtitle: 'Ôn luyện các câu hỏi có lời giải chi tiết',
              onTap: () {
                _showDevelopmentDialog(context);
              }
          )
        ],
      ),
    );
  }

  void _showDevelopmentDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          backgroundColor: Colors.white,
          child: Container(
            padding: EdgeInsets.all(24.w),
            width: MediaQuery.of(context).size.width * 0.85,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    color: const Color(0xFF0284C7),
                    size: 28.sp,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  "Thông báo",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColor.textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  "Tính năng này hiện đang trong quá trình phát triển và kiểm thử hệ thống. Vui lòng quay lại sau!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColor.textSecondary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.buttonPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Tôi đã hiểu",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColor.primaryVariant, // Màu xanh như trong hình
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppColor.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppColor.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColor.textDisabled),
          ],
        ),
      ),
    );
  }
}
