import 'package:client_app/config/themes/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermsConditionPage extends StatelessWidget {
  const TermsConditionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.priAppbar,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: true,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              'Điều khoản sử dụng',
              style: TextStyle(
                color: AppColor.textpriCol,
                fontWeight: FontWeight.w700,
                fontSize: 24.sp,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _condition(
                  1,
                  "Chấp nhận điều khoản",
                  "Chào mừng bạn đến với ứng dụng giáo dục của chúng tôi. Bằng cách tải xuống, cài đặt hoặc sử dụng ứng dụng, bạn đồng ý tuân thủ và chịu sự ràng buộc bởi các điều khoản sử dụng này. Nếu bạn không đồng ý với bất kỳ phần nào của các điều khoản này, vui lòng không sử dụng dịch vụ của chúng tôi.",
                ),
                SizedBox(height: 10.h),
                _condition(
                  2,
                  "Quyền sở hữu trí tuệ",
                  "Tất cả nội dung có trong ứng dụng này, bao gồm nhưng không giới hạn ở văn bản, đồ họa, logo, biểu tượng, hình ảnh, clip âm thanh và phần mềm, là tài sản của chúng tôi hoặc các nhà cung cấp nội dung của chúng tôi và được bảo vệ bởi luật sở hữu trí tuệ quốc tế.\n\nBạn không được sao chép, phân phối, sửa đổi hoặc tạo các tác phẩm phái sinh từ bất kỳ nội dung nào mà không có sự cho phép trước bằng văn bản của chúng tôi.",
                ),
                SizedBox(height: 10.h),
                _condition(
                  3,
                  "Tài khoản người dùng",
                  "Khi tạo tài khoản, bạn có trách nhiệm duy trì tính bảo mật của tài khoản và mật khẩu của mình. Bạn đồng ý chịu trách nhiệm cho tất cả các hoạt động xảy ra dưới tài khoản của mình. Chúng tôi có quyền từ chối dịch vụ hoặc chấm dứt tài khoản theo quyết định riêng của mình.",
                ),
                SizedBox(height: 10.h),
                _condition(
                  4,
                  "Sử dụng được phép",
                  "Bạn đồng ý chỉ sử dụng ứng dụng cho các mục đích hợp pháp và theo cách không vi phạm quyền của bất kỳ bên thứ ba nào. Nghiêm cấm mọi hành vi gây cản trở hoặc làm gián đoạn việc cung cấp dịch vụ hoặc máy chủ kết nối với ứng dụng.",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _condition(int index, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //Title
        Row(
          children: [
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                color: Color(0xffC8D9E6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              '$title',
              style: TextStyle(
                color: AppColor.textpriCol,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Text(
          '$content',
          textAlign: TextAlign.justify,
          style: TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.w400,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 15),
      ],
    );
  }
}
