import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermsConditionPage extends StatefulWidget {
  const TermsConditionPage({super.key});

  @override
  State<TermsConditionPage> createState() => _TermsConditionPageState();
}

class _TermsConditionPageState extends State<TermsConditionPage> {
  // Biến quản lý trạng thái hiển thị nút cuộn lên đầu
  bool _showBackToTopButton = false;

  // Khởi tạo ScrollController
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Lắng nghe sự kiện cuộn
    _scrollController.addListener(() {
      // Nếu lướt xuống quá 200 pixel thì hiện nút
      if (_scrollController.offset >= 200 && !_showBackToTopButton) {
        setState(() {
          _showBackToTopButton = true;
        });
      }
      // Nếu lướt lên trên 200 pixel thì ẩn nút
      else if (_scrollController.offset < 200 && _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = false;
        });
      }
    });
  }

  @override
  void dispose() {
    // Giải phóng bộ nhớ
    _scrollController.dispose();
    super.dispose();
  }

  // Hàm xử lý khi bấm nút cuộn lên đầu trang
  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500), // Thời gian cuộn
      curve: Curves.easeInOut, // Hiệu ứng cuộn mượt
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: AppColor.appBackground,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Điều khoản sử dụng',
          style: TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.w700,
            fontSize: 20.sp,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Container(
            padding: EdgeInsets.all(20.w),
            margin: EdgeInsets.only(bottom: 40.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Phần Header mở đầu
                Text(
                  'Cập nhật lần cuối: 11/03/2026',
                  style: TextStyle(
                    color: const Color(0xff54708B),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Điều khoản và Điều kiện',
                  style: TextStyle(
                    color: const Color(0xff273343),
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                // Đường gạch chân dưới tiêu đề
                Container(
                  height: 3.h,
                  width: 50.w,
                  decoration: BoxDecoration(
                    color: const Color(0xffC8D9E6),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 24.h),

                // Các đoạn Intro
                _introText("Chào mừng Bạn đến với ÔnThiCCHNMôiGiớiBĐS - ứng dụng luyện thi chứng chỉ hành nghề môi giới bất động sản của Công ty TNHH AUTOMATION LAND"),
                SizedBox(height: 16.h),
                _introText("Bạn vui lòng đọc kỹ Điều khoản sử dụng (“Điều khoản”) trước khi cài đặt và/hoặc sử dụng Ứng dụng hoặc Nền Tảng. Việc Bạn cài đặt và/hoặc truy cập và/hoặc sử dụng Ứng dụng và/hoặc truy cập Nền Tảng và/hoặc sử dụng Dịch vụ (như được định nghĩa dưới dây) thông qua Ứng dụng và/hoặc Nền Tảng được hiểu là Bạn đã đọc, hiểu và đồng ý với Điều khoản này. Điều khoản này và các Chính sách của AUTOMATION LAND tạo thành thỏa thuận pháp lý dưới hình thức điện tử giữa Bạn và AUTOMATION LAND (“Hợp Đồng”). Hợp Đồng áp dụng cho việc Bạn sử dụng Dịch vụ được cung cấp bởi AUTOMATION LAND . Nếu Bạn không đồng ý với Điều khoản, vui lòng không sử dụng hoặc không tiếp tục sử dụng Ứng dụng hoặc Dịch vụ hoặc Nền Tảng."),
                SizedBox(height: 16.h),
                _introText("AUTOMATION LAND có thể điều chỉnh Hợp Đồng tại bất kỳ thời điểm nào và sẽ thông báo đến bạn qua Ứng Dụng và/hoặc địa chỉ email đăng ký của Bạn. Phiên bản cập nhật sẽ được công bố tại trang web Automation Land Company | Real Estate Software Solutions và/hoặc trên Ứng dụng. Bạn có trách nhiệm thường xuyên kiểm tra Điều khoản. Việc tiếp tục sử dụng Ứng dụng và/hoặc Dịch vụ sau khi có bất kỳ thay đổi nào về Điều khoản và/hoặc Hợp Đồng sẽ mặc nhiên được coi là Bạn đã chấp thuận, đồng ý và bị ràng buộc đối với Điều khoản và những thay đổi đó. Nếu Bạn là Khách hàng, Người dùng mà không đồng ý với điều chỉnh, thay đổi của Hợp Đồng, Bạn có quyền đơn phương chấm dứt Hợp Đồng."),
                SizedBox(height: 16.h),
                _introText("AUTOMATION LAND liên tục thay đổi và cải thiện Dịch Vụ của mình. Do đó, theo kế hoạch và quyết định của mình sẽ tiến hành nâng cấp, cập nhật thường xuyên các phiên bản, thêm hay bớt các tính năng, đặc tính của Dịch Vụ mà không cần có được sự đồng ý trước của Người dùng. AUTOMATION LAND cũng có thể ngưng hay dừng một phần hoặc toàn bộ Dịch Vụ, trong trường hợp này, AUTOMATION LAND sẽ thực hiện thông báo trước cho Người dùng theo Thỏa Thuận này hoặc theo quy định pháp luật."),
                SizedBox(height: 24.h),

                // Danh sách điều khoản
                _condition(
                  1,
                  "Định nghĩa",
                  "“AUTOMATION LAND” là Công ty trách nhiệm hữu hạn AUTOMATION LAND\n“ÔnThiCCHNMôiGiớiBĐS” là giải pháp công nghệ hỗ trợ người dùng thực hiện việc ôn luyện và hệ thống hóa kiến thức pháp luật, chuyên môn nghiệp vụ phục vụ cho kỳ thi sát hạch chứng chỉ hành nghề môi giới bất động sản và là một giải pháp công nghệ để luyện thi chứng chỉ hành nghề môi giới.",
                ),
                _condition(
                  2,
                  "Hành vi vi phạm",
                  "Khi sử dụng Dịch Vụ, Người dùng bị nghiêm cấm thực hiện hoặc yêu cầu, chỉ đạo, hay tác động để bất kỳ bên thứ ba thực hiện một số hành vi bao gồm nhưng không giới hạn:\n2.1. Sao chép, chỉnh sửa, tái tạo, tạo ra sản phẩm mới hoặc phiên bản phát sinh của Dịch Vụ.\n2.2. Bán, chuyển giao, cấp quyền lại, tiết lộ hoặc hình thức chuyển giao khác hoặc đưa một phần hoặc toàn bộ dữ liệu cấu thành của Dịch Vụ cho bất kỳ bên thứ ba ngoại trừ những phần dữ liệu mà Người dùng là chủ sở hữu hợp pháp.\n2.3. Di chuyển, xóa bỏ, thay đổi bất kỳ thông báo chính đáng hoặc dấu hiệu nào của Dịch Vụ (bao gồm nhưng không giới hạn các tuyên bố về bản quyền).\n2.4. Thiết kế lại, biên dịch, tháo gỡ, chỉnh sửa, đảo lộn thiết kế của Dịch Vụ.\n2.5. Thay đổi hoặc hủy bỏ trạng thái ban đầu của Dịch Vụ.\n2.6. Lợi dụng Dịch Vụ để thực hiện bất kỳ hành động gây hại cho an toàn thông tin, an ninh mạng của Chúng tôi, bao gồm nhưng không giới hạn sử dụng dữ liệu hoặc truy cập vào máy chủ hệ thống hoặc tài khoản không được phép; truy cập vào hệ thống mạng để xóa bỏ, chỉnh sửa và thêm các thông tin; phát tán các chương trình độc hại, virus hoặc thực hiện bất kỳ hành động nào khác nhằm gây hại hoặc phá hủy hệ thống mạng.\n2.7. Đăng nhập và sử dụng Dịch Vụ bằng một phần mềm tương thích của bên thứ ba hoặc hệ thống không được phát triển, cấp quyền hoặc chấp thuận bởi Chúng tôi.\n2.8. Sử dụng, bán, cho mượn, sao chép, chỉnh sửa, kết nối tới, phiên dịch, phát hành, công bố các thông tin liên quan đến Dịch Vụ, xây dựng website sao chép/ website giả mạo để công bố các thông tin này hoặc để phát triển các sản phẩm phái sinh, công việc hoặc Dịch Vụ.\n2.9. Lợi dụng Dịch Vụ để đăng tải, chuyển, truyền hoặc lưu trữ các thông tin vi phạm Pháp luật, vi phạm thuần phong mỹ tục của dân tộc; phân biệt và gây chia rẽ chủng tộc; xúc phạm, làm tổn hại quyền lợi hợp pháp của các cá nhân hoặc tổ chức.\n2.10. Lợi dụng Dịch Vụ để sử dụng, đăng tải, chuyển, truyền hoặc lưu trữ bất kỳ nội dung vi phạm quyền sở hữu trí tuệ, bí mật kinh doanh hoặc quyền pháp lý của bên thứ ba;\n2.11. Lợi dụng Dịch Vụ hoặc các Dịch Vụ khác được cung cấp bởi Chúng tôi trong bất kỳ hình thức vi phạm Pháp luật nào, cho bất kỳ mục đích bất hợp pháp nào và/hoặc quấy rối, tác động tiêu cực tới trải nghiệm của Người dùng khác.\n2.12. Lợi dụng các sản phẩm được tạo ra từ trí tuệ nhân tạo AI do Công ty triển khai để chỉnh sửa, thay đổi cho các mục đích vi phạm các quy định Pháp luật, hoặc trái với đạo đức, thuần phong mỹ tục.\n2.13. Vi phạm Chính sách cộng đồng và các hình thức, hành vi vi phạm pháp luật khác.",
                ),
                _condition(
                  3,
                  "Thu thập, sử dụng và bảo vệ thông tin người dùng",
                  "3.1. Dữ liệu cá nhân cơ bản do Người dùng cung cấp, bao gồm:\n(1) Thông tin dữ liệu cá nhân do Người dùng cung cấp nhằm định danh của Người dùng khi khởi tạo Tài khoản cũng như trong suốt quá trình Người dùng sử dụng Dịch Vụ bao gồm: Số điện thoại, Họ và tên, tuổi, giới tính, mối quan hệ gia đình, thông tin CMND/CCCD/Hộ chiếu, hình ảnh cá nhân, thư điện tử.\n(2) Nội dung Người dùng khởi tạo công khai hoặc chủ động cung cấp cho AUTOMATION LAND trong quá trình sử dụng Dịch Vụ bao gồm nhưng không giới hạn: Các miêu tả công khai; ảnh đại diện, ảnh bìa; tên liên hệ tùy chỉnh; thông tin khảo sát Người dùng điền thông qua sử dụng Dịch Vụ.\n(3) Trường hợp Người dùng là đại diện của Pháp nhân, tổ chức, doanh nghiệp: Tên của Pháp nhân, tổ chức, doanh nghiệp; Mã số doanh nghiệp, mã số thuế; Địa chỉ trụ sở đăng ký; Địa chỉ liên hệ; Người đại diện theo Pháp luật và thông tin của người đại diện theo Pháp luật như Người dùng cá nhân tại mục (1); Chức vụ; Địa chỉ thư điện tử (email) quản trị; Tên của người quản trị tài khoản; Số điện thoại của người quản trị tài khoản.\n3.2. Khi Người dùng tương tác, trao đổi với bên thứ ba ngoài Chúng tôi thông qua Dịch Vụ, các trao đổi, thông tin của Người dùng có thể được các bên thứ ba này thu thập và xử lý. Việc xử lý và chia sẻ của các bên thứ ba này cho bên khác nằm ngoài khả năng kiểm soát của Chúng tôi. Người dùng tự chịu mọi trách nhiệm với các thông tin mà mình chủ động cung cấp cho bên thứ ba.\nNhằm đảm bảo tốt nhất quyền lợi của mình, Người dùng vui lòng tự kiểm soát thông tin và đánh giá rủi ro (nếu có) trước khi chủ động cung cấp cho bên thứ ba.\n3.3. Kinh doanh dịch vụ tiếp thị, quảng cáo, giới thiệu sản phẩm, hàng hóa, dịch vụ phù hợp với nhu cầu của Người dùng hoặc Ứng dụng và/ hoặc đối tác cho rằng Người dùng quan tâm theo nội dung, phương thức, hình thức, tần suất như sau NT: AUTOMATION LAND sẽ giới thiệu thông tin các sản phẩm, dịch vụ do ứng dụng và đối tác cung cấp; gửi qua phương tiện truyền thông điện tử, tiếp thị trực tiếp; hiển thị trên các vùng quảng cáo được đặt trên ÔnThiCCHNMôiGiớiBĐS\n3.4. Tần suất quảng cáo: phù hợp theo quy định pháp luật về quảng cáo.",
                ),
                _condition(
                  4,
                  "Các trường hợp xử lý dữ liệu cá nhân không cần sự đồng ý của người dùng",
                  "4.1. Trong trường hợp khẩn cấp, cần xử lý ngay dữ liệu cá nhân có liên quan đến bảo vệ tính mạng, sức khoẻ của Người dùng hoặc người khác.\n4.2. Việc tiếp nhận, chia sẻ, chuyển giao dữ liệu cá nhân theo quy định của luật.\n4.3. Việc xử lý dữ liệu của cơ quan nhà nước có thẩm quyền trong trường hợp tình trạng khẩn cấp về quốc phòng, an ninh quốc gia, trật tự toàn xã hội, thảm họa lớn, dịch bệnh nguy hiểm; khi có nguy cơ đe dọa an ninh, quốc phòng nhưng chưa đến mức ban bố tình trạng khẩn cấp; phòng, chống bạo loạn, khủng bộ, phòng, chống tội phạm và vi phạm Pháp luật theo quy định của luật.\n4.4. Để thực hiện nghĩa vụ theo hợp đồng của Chủ thể dữ liệu với cơ quan, tổ chức, cá nhân có liên quan theo quy định của luật.\n4.5. Phục vụ hoạt động của cơ quan nhà nước đã được quy định theo luật chuyên ngành.",
                ),
                _condition(
                  5,
                  "Bảo mật thông tin",
                  "5.1. AUTOMATION LAND không ngừng nỗ lực bảo vệ Người dùng trước các nguy cơ về an toàn thông tin. Về mặt kỹ thuật, ÔnThiCCHNMôiGiớiBĐS liên tục duy trì tích hợp các tính năng bảo mật mạnh mẽ và chuyên sâu nhằm bảo vệ Thông tin Tài khoản của Người dùng được lưu trữ và xử lý một cách an toàn.\n5.2. Tuy nhiên, Người dùng đồng ý rằng mức độ bảo mật còn phụ thuộc vào Thiết bị Người dùng đang sử dụng, kết nối internet hoặc kết nối nội bộ của Người dùng và các yếu tố khác thuộc về trách nhiệm của Bên thứ ba.\n5.3. AUTOMATION LAND cam kết bảo vệ quyền riêng tư và bảo mật thông tin của Người dùng.",
                ),
                _condition(
                  6,
                  "Sở hữu trí tuệ",
                  "Thương hiệu ÔnThiCCHNMôiGiớiBĐS và các thương hiệu liên quan đến ÔnThiCCHNMôiGiớiBĐS được phát triển và thuộc quyền sở hữu và/hoặc quyền sử dụng hợp pháp của AUTOMATION LAND. Ngoại trừ nội dung Người dùng tải lên khi sử dụng Dịch Vụ, toàn bộ các đối tượng quyền sở hữu trí tuệ liên quan đến ÔnThiCCHNMôiGiớiBĐS, bao gồm nhưng không giới hạn mã nguồn, hình ảnh, dữ liệu, thông tin, nội dung chứa đựng trong đó, các sửa đổi, bổ sung, cập nhật, nâng cấp và các tài liệu hướng dẫn liên quan (nếu có) đều thuộc quyền sở hữu và/hoặc quyền sử dụng hợp pháp của các Chủ thể quyền nói trên và không cá nhân, tổ chức nào được phép sao chép, tái tạo, phân phối, hoặc xâm phạm tới quyền của chủ sở hữu và/hoặc quyền sử dụng nếu không có sự đồng ý và cho phép bằng văn bản của AUTOMATION LAND.",
                ),
                _condition(
                  7,
                  "Sử dụng dịch vụ tính phí",
                  "Dịch Vụ được cung cấp trên ÔnThiCCHNMôiGiớiBĐS về cơ bản là các dịch vụ miễn phí. Ngoài ra, AUTOMATION LAND hoặc đối tác sẽ triển khai không thu phí hoặc thu phí đối với Người dùng một số Dịch Vụ. Các mức phí tương ứng với từng gói sử dụng Dịch Vụ (nếu có) sẽ được AUTOMATION LAND hoặc đối tác công bố đến Người dùng. Trong trường hợp Người dùng lựa chọn các Dịch Vụ thu phí (nếu có), phí Dịch Vụ sẽ được thu theo quy định của Apple Store hoặc Play Store.",
                ),

                _condition(
                  8,
                  "Từ chối trách nhiệm đảm bảo",
                  "Mặc dù AUTOMATION LAND nỗ lực tối đa để duy trì tính ổn định của Dịch Vụ, tuy nhiên những nỗ lực đó có thể sẽ không đáp ứng được mọi kỳ vọng của Người dùng. AUTOMATION LAND không đưa ra bất cứ đảm bảo nào bao gồm nhưng không giới hạn những bảo đảm về tính ổn định của Dịch Vụ, bảo mật an toàn thông tin, tính xác thực của thông tin.\nTrong mọi trường hợp, Người dùng đảm bảo rằng Người dùng sẽ miễn trừ AUTOMATION LAND khỏi mọi trách nhiệm liên quan đến bất kỳ tổn thất, thiệt hại, chi phí nào.\nKHÔNG CÓ HỆ THỐNG KỸ THUẬT HAY BIỆN PHÁP AN NINH, BẢO MẬT NÀO LÀ AN TOÀN TUYỆT ĐỐI có thể chống lại được tất cả các 'hacker', 'tamper'; do đó, trong trường hợp thông tin cá nhân của Người dùng bị lộ do bị hack hoặc các nguyên nhân khác nằm ngoài tầm kiểm soát của AUTOMATION LAND thì Người dùng theo đây đồng ý miễn cho AUTOMATION LAND toàn bộ trách nhiệm có liên quan.",
                ),
                _condition(
                  9,
                  "Thông tin liên hệ xử lý dữ liệu cá nhân và báo cáo vi phạm",
                  "9.1. Nếu Người dùng tin rằng bất kỳ Nội dung nào có dấu hiệu vi phạm quyền của Người dùng, vui lòng thông báo cho AUTOMATION LAND.\n9.2. AUTOMATION LAND sẽ xem xét và xử lý từng thông báo vi phạm và thông báo lại kết quả cho bên khiếu nại.\n9.3. Mọi Thông báo vi phạm đề nghị phải được gửi tới địa chỉ email: automationland.vn@gmail.com hoặc địa chỉ: 35 Hoàng Sa, Phường Sài Gòn, Hồ Chí Minh, Việt Nam.\n9.4. Trong trường hợp Người dùng có bất kỳ câu hỏi nào liên quan đến quy định bảo vệ dữ liệu cá nhân, Người dùng vui lòng liên hệ trực tiếp: 35 Hoàng Sa, Phường Sài Gòn, Hồ Chí Minh, Việt Nam.",
                ),
                _condition(
                  10,
                  "Luật áp dụng",
                  "Tất cả các vấn đề phát sinh từ hoặc liên quan đến việc thực hiện Thỏa Thuận này đều được giải thích và điều chỉnh theo quy định của Pháp luật nước Cộng Hoà Xã Hội Chủ Nghĩa Việt Nam. Các bên thừa nhận luật áp dụng để giải quyết tranh chấp chỉ là Pháp luật của Việt Nam.",
                ),
                _condition(
                  11,
                  "Các điều khoản chung",
                  "11.1. Thỏa Thuận này cấu thành toàn bộ thỏa thuận giữa AUTOMATION LAND và Người dùng.\n11.2. Trong trường hợp một hoặc một số điều khoản xung đột với luật pháp Việt Nam, điều khoản đó sẽ được chỉnh sửa cho phù hợp, phần còn lại vẫn giữ nguyên giá trị.\n11.3. Việc AUTOMATION LAND không thực hiện, hoặc trì hoãn thực hiện bất kỳ quyền nào theo Thỏa Thuận này sẽ không được hiểu là sự từ bỏ quyền đó.\n11.4. Thỏa Thuận này có hiệu lực kể từ ngày được AUTOMATION LAND công bố chính thức và sẽ được cập nhật theo từng thời kỳ.",
                ),

                // Lời cảm ơn cuối trang
                Padding(
                  padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                  child: Text(
                    "Trân trọng cảm ơn Người dùng đã sử dụng sản phẩm và Dịch Vụ của AUTOMATION LAND",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xff4A5568),
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      fontSize: 14.sp,
                      height: 1.5,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
      // AnimatedOpacity để ẩn/hiện nút mượt mà
      floatingActionButton: AnimatedOpacity(
        opacity: _showBackToTopButton ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: FloatingActionButton(
          onPressed: _showBackToTopButton ? _scrollToTop : null,
          backgroundColor: const Color(0xff2A4E6C),
          elevation: 2,
          child: const Icon(Icons.arrow_upward, color: Colors.white),
        ),
      ),
    );
  }

  // Widget hỗ trợ in các đoạn Intro
  Widget _introText(String text) {
    return Text(
      text,
      textAlign: TextAlign.left,
      style: TextStyle(
        color: const Color(0xff4A5568),
        fontWeight: FontWeight.w400,
        fontSize: 14.sp,
        height: 1.5,
      ),
    );
  }

  // Widget hiển thị từng điều khoản
  Widget _condition(int index, String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: const Color(0xffE2EAF1),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: const Color(0xff273343),
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xff273343),
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            content,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: const Color(0xff4A5568),
              fontWeight: FontWeight.w400,
              fontSize: 14.sp,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
