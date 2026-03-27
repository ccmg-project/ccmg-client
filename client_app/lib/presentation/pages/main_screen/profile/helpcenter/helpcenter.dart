import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/atoms/assets/app_images.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Trung tâm Trợ giúp",
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.textpriCol,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: AppColor.textpriCol,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.grey.shade600),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Chủ đề phổ biến",
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 16.h),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  _buildContainerCard(
                    "tài khoản",
                    SvgPicture.asset(AppVector.iconAccountCircle),
                  ),
                  _buildContainerCard(
                    "Thanh toán",
                    SvgPicture.asset(AppVector.iconPayments),
                  ),
                  _buildContainerCard(
                    "Lỗi kỹ thuật",
                    SvgPicture.asset(AppVector.iconBuild),
                  ),
                  _buildContainerCard(
                    "Hướng dẫn",
                    SvgPicture.asset(AppVector.iconDescription),
                  ),
                ],
              ),

              Text(
                "Liên hệ trục tiếp",
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        AppVector.iconForum,
                        color: Colors.white,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        "Gửi tin nhắn",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border.all(color: AppColor.primary, width: 2.w),
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        AppVector.iconCall,
                        color: AppColor.primary,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        "Gọi hỗ trợ",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColor.primary,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                "Câu hỏi thường gặp",
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 16.h),
              _buildContainerQuestion('Làm sao để thay đổi mật khẩu?'),
              SizedBox(height: 12.h),
              _buildContainerQuestion('Chính sách hoàn tiền như thế nào?'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContainerCard(String title, Widget iconPath) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColor.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: iconPath,
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColor.textpriCol,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContainerQuestion(String question) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              question,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppColor.textpriCol,
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16.sp,
            color: Colors.grey.shade600,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.help_outline,
                  color: AppColor.primaryBlue,
                  size: 28.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    "Chào mừng đến với Trung tâm Trợ giúp",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              "Tìm câu trả lời cho các câu hỏi thường gặp hoặc liên hệ với bộ phận hỗ trợ của chúng tôi.",
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: AppColor.primaryBlue,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.textpriCol,
          ),
        ),
      ],
    );
  }

  Widget _buildFaqList() {
    final faqs = [
      {
        "title": "Làm thế nào để tải tài liệu ôn thi về máy?",
        "content":
            "Hiện tại, ứng dụng chỉ cho phép ôn tập trực tuyến để đảm bảo tính cập nhật của nội dung.",
      },
      {
        "title": "Nội dung ôn thi có được cập nhật không?",
        "content":
            "Có. Đội ngũ chúng tôi liên tục theo dõi các thay đổi trong Luật Kinh doanh Bất động sản mới nhất.",
      },
      {
        "title": "Tôi quên mật khẩu, phải làm sao?",
        "content":
            "Vui lòng sử dụng tính năng 'Quên mật khẩu' trên màn hình đăng nhập.",
      },
    ];

    return Column(
      children: faqs
          .map(
            (faq) =>
                _buildFaqItem(title: faq["title"]!, content: faq["content"]!),
          )
          .toList(),
    );
  }

  Widget _buildFaqItem({required String title, required String content}) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Theme(
        // Cấu hình Theme tại đây để xóa hiệu ứng xám khi click (InkWell effect)
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          leading: Icon(
            Icons.question_mark_outlined,
            color: AppColor.primaryBlue,
            size: 24.sp,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColor.textpriCol,
            ),
          ),
          iconColor: AppColor.primaryBlue,
          collapsedIconColor: Colors.grey.shade600,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(left: 56.w, right: 16.w, bottom: 16.h),
              child: Text(
                content,
                style: TextStyle(
                  fontSize: 15.sp,
                  height: 1.4,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    final contacts = [
      {
        "icon": Icons.email_outlined,
        "label": "Hỗ trợ qua Email",
        "value": "support@diaocviet.com",
      },
      {
        "icon": Icons.phone_outlined,
        "label": "Đường dây nóng",
        "value": "1900-1234 (Từ 8h - 17h)",
      },
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: contacts
              .map(
                (contact) => Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: _buildContactInfo(
                    icon: contact["icon"] as IconData,
                    label: contact["label"] as String,
                    value: contact["value"] as String,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildContactInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColor.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: AppColor.primaryBlue, size: 24.sp),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 4.h),
              GestureDetector(
                onTap: () {},
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColor.primaryBlue,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.none, // Bỏ gạch chân
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
