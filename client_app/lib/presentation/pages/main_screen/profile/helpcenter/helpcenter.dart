import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/atoms/assets/app_images.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../molecules/profile/helpcenter/faq_question_card.dart';
import '../../../../molecules/profile/helpcenter/support_channel_card.dart';
import '../../../../molecules/profile/helpcenter/topic_card.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        title: Text(
          "Chăm sóc khách hàng",
          style: TextStyle(
            fontSize: 25.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.textpriCol,
          ),
        ),
        backgroundColor: AppColor.appBackground,
        elevation: 0,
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
                // "Liên hệ trục tiếp",
                "Kênh hỗ trợ chính",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 16.h),
              SupportChannelCard(
                title: "Chat với Zalo OA",
                subtitle: "Nhận phản hồi nhanh nhất từ admin",
                icon: Icons.chat_bubble,
                isPrimary: true,
                onTap: () {},
              ),
              SupportChannelCard(
                title: "Quan tâm Zalo OA",
                subtitle: "Nhận thông báo trắc nghiệm & cập nhật mới",
                icon: Icons.notifications,
                onTap: () {},
              ),
              SupportChannelCard(
                title: "Liên kết số điện thoại",
                subtitle: "Để nhận thông báo lịch thi quan trọng",
                icon: Icons.phone_in_talk_outlined,
                onTap: () {},
              ),
              SizedBox(height: 16.h),
              // Container(
              //   padding: EdgeInsets.all(16.w),
              //   decoration: BoxDecoration(
              //     color: AppColor.primary,
              //     borderRadius: BorderRadius.circular(30.r),
              //   ),
              //   child: Center(
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         SvgPicture.asset(
              //           AppVector.iconForum,
              //           color: Colors.white,
              //         ),
              //         SizedBox(width: 10.w),
              //         Text(
              //           "Gửi tin nhắn",
              //           style: TextStyle(
              //             fontSize: 16.sp,
              //             color: Colors.white,
              //             fontWeight: FontWeight.w600,
              //             height: 1.4,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
              // SizedBox(height: 10.h),
              // Container(
              //   padding: EdgeInsets.all(16.w),
              //   decoration: BoxDecoration(
              //     color: Colors.transparent,
              //     border: Border.all(color: AppColor.primary, width: 2.w),
              //     borderRadius: BorderRadius.circular(30.r),
              //   ),
              //   child: Center(
              //     child: Row(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         SvgPicture.asset(
              //           AppVector.iconCall,
              //           color: AppColor.primary,
              //         ),
              //         SizedBox(width: 10.w),
              //         Text(
              //           "Gọi hỗ trợ",
              //           style: TextStyle(
              //             fontSize: 16.sp,
              //             color: AppColor.primary,
              //             fontWeight: FontWeight.w600,
              //             height: 1.4,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
              // SizedBox(height: 16.h),
              Text(
                "Chủ đề phổ biến",
                style: TextStyle(
                  fontSize: 16.sp,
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
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.3,
                children: [
                  // ĐỔI THÀNH TopicCard và truyền tham số dạng named (title:, iconPath:)
                  TopicCard(
                    title: "Tài khoản",
                    iconPath: SvgPicture.asset(AppVector.iconProfileActive),
                  ),
                  TopicCard(
                    title: "Thanh toán",
                    iconPath: SvgPicture.asset(AppVector.iconPayments),
                  ),
                  TopicCard(
                    title: "Lỗi kỹ thuật",
                    iconPath: SvgPicture.asset(AppVector.iconBuild),
                  ),
                  TopicCard(
                    title: "Hướng dẫn thi",
                    iconPath: SvgPicture.asset(AppVector.iconDescription),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              Text(
                "Câu hỏi thường gặp",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.textpriCol,
                ),
              ),
              SizedBox(height: 16.h),
              FaqQuestionCard(
                question: 'Làm sao để thay đổi mật khẩu?',
                onTap: () {}, // Thêm onTap nếu cần
              ),
              SizedBox(height: 12.h),
              FaqQuestionCard(
                question: 'Chính sách hoàn tiền như thế nào?',
                onTap: () {},
              ),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildSupportChannelCard({
  //   required String title,
  //   required String subtitle,
  //   required IconData icon,
  //   bool isPrimary = false, // true = box xanh Zalo OA, false = box trắng
  //   VoidCallback? onTap,    // Thêm action này
  // }) {
  //   // Mã màu xanh của box Zalo OA
  //   final Color blueZalo = const Color(0xFF2C5A86);
  //
  //   return Container(
  //     margin: EdgeInsets.only(bottom: 12.h),
  //     decoration: BoxDecoration(
  //       color: isPrimary ? blueZalo : Colors.white,
  //       borderRadius: BorderRadius.circular(16.r),
  //       boxShadow: isPrimary
  //           ? []
  //           : [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.05),
  //           spreadRadius: 1,
  //           blurRadius: 5,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     // Bọc Material và InkWell để có hiệu ứng nhấn (ripple effect)
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         onTap: onTap,
  //         borderRadius: BorderRadius.circular(16.r), // Bo góc cho hiệu ứng khớp với viền
  //         child: Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
  //           child: Row(
  //             children: [
  //               // Icon Box
  //               Container(
  //                 padding: EdgeInsets.all(12.w),
  //                 decoration: BoxDecoration(
  //                   color: isPrimary
  //                       ? Colors.white.withOpacity(0.15)
  //                       : const Color(0xFFF0F4F7),
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: Icon(
  //                   icon,
  //                   color: isPrimary ? Colors.white : blueZalo,
  //                   size: 24.sp,
  //                 ),
  //               ),
  //               SizedBox(width: 14.w),
  //               // Texts
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       title,
  //                       style: TextStyle(
  //                         fontSize: 15.sp,
  //                         fontWeight: FontWeight.bold,
  //                         color: isPrimary ? Colors.white : AppColor.textpriCol,
  //                       ),
  //                     ),
  //                     SizedBox(height: 4.h),
  //                     Text(
  //                       subtitle,
  //                       style: TextStyle(
  //                         fontSize: 12.sp,
  //                         color: isPrimary ? Colors.white70 : Colors.grey.shade600,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               // Arrow Icon
  //               Icon(
  //                 Icons.arrow_forward_ios,
  //                 size: 14.sp,
  //                 color: isPrimary ? Colors.white : Colors.grey.shade400,
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  //
  // Widget _buildContainerCard(String title, Widget iconPath) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16.r),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.05),
  //           spreadRadius: 1,
  //           blurRadius: 5,
  //           offset: Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Center(
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Container(
  //             padding: EdgeInsets.all(14.w),
  //             decoration: BoxDecoration(
  //               color: AppColor.primaryBlue.withValues(alpha: 0.1),
  //               borderRadius: BorderRadius.circular(16.r),
  //             ),
  //             child: iconPath,
  //           ),
  //           SizedBox(height: 12.h),
  //           Text(
  //             title,
  //             style: TextStyle(
  //               fontSize: 15.sp,
  //               fontWeight: FontWeight.w600,
  //               color: AppColor.textpriCol,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  //
  // Widget _buildContainerQuestion(String question) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16.r),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.05),
  //           spreadRadius: 1,
  //           blurRadius: 5,
  //           offset: Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: Text(
  //             question,
  //             style: TextStyle(
  //               fontSize: 14.sp,
  //               fontWeight: FontWeight.w500,
  //               color: AppColor.textpriCol,
  //             ),
  //           ),
  //         ),
  //         Icon(
  //           Icons.keyboard_arrow_down_rounded,
  //           size: 24.sp,
  //           color: Colors.grey.shade600,
  //         ),
  //       ],
  //     ),
  //   );
  // }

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
