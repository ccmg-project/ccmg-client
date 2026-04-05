import 'package:carousel_slider/carousel_slider.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
// import 'package:client_app/logic/models/course.model.dart';
// import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/topic_lessons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:marquee/marquee.dart';
import 'dart:convert';

class HomePage extends StatefulWidget {
  final void Function()? onOpenDrawer;
  const HomePage({super.key, this.onOpenDrawer});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _displayName = '';
  bool _loading = true;

  final _userCtrl = UserController();

  int _currentBannerIndex = 0;
  // dữ liệu từ json
  List<dynamic> _allCoursesFromJson = [];
  List<dynamic> _displayedCourses = [];
  List<dynamic> _bannersFromJson = [];
  List<String> _sources = ["AutomationLand", "GRESA", "TREBS"];
  int _selectedSourceIndex = 0;

  @override
  void initState() {
    super.initState();
    _taiDuLieu();
  }

  Future<void> _taiDuLieu() async {
    setState(() => _loading = true);
    try {
      final name = await _userCtrl.getDisplayName();
      String jsonString = await rootBundle.loadString('assets/data/data.json');
      final jsonData = jsonDecode(jsonString);
      if (!mounted) return;
      setState(() {
        _displayName = (name ?? 'Người dùng').trim();
        if (jsonData is List) {
          _allCoursesFromJson = jsonData;
        } else if (jsonData is Map) {
          _allCoursesFromJson = jsonData['courses'] ?? jsonData['data'] ?? [];
          _bannersFromJson = jsonData['banners'] ?? [];
        }
        _filterCoursesBySource(); // Lọc data cho Tab mặc định
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _filterCoursesBySource() {
    String currentSource = _sources[_selectedSourceIndex];
    setState(() {
      _displayedCourses = _allCoursesFromJson
          .where((course) => course['source'] == currentSource)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColor.appBackground, // Dùng AppColor
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _taiDuLieu,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          children: [
                            SizedBox(height: 15.h),
                            _buildPromotionBanner(),
                            SizedBox(height: 15.h),
                            _buildMainFeatureSlider(),
                            SizedBox(
                              child: GridView.count(
                                shrinkWrap: true,
                                crossAxisCount: 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1,
                                physics: const NeverScrollableScrollPhysics(), // Tắt scroll của gridview
                                children: [
                                  _buildItem(
                                    icon: AppVector.iconExam,
                                    title: "Trắc nghiệm",
                                    iconColor: Colors.blue,
                                    bgColor: Colors.blue.withOpacity(0.2),
                                  ),
                                  _buildItem(
                                    icon: AppVector.iconEssay,
                                    title: "Tự luận",
                                    iconColor: Colors.green,
                                    bgColor: Colors.green.withOpacity(0.2),
                                  ),
                                  _buildItem(
                                    icon: AppVector.iconOclock,
                                    title: "Lịch sử",
                                    iconColor: Colors.orange,
                                    bgColor: Colors.orange.withOpacity(0.2),
                                  ),
                                  _buildItem(
                                    icon: AppVector.iconHelp,
                                    title: "Hỗ trợ",
                                    iconColor: Colors.purple,
                                    bgColor: Colors.purple.withOpacity(0.2),
                                  ),
                                  _buildItem(
                                    icon: AppVector.iconWrong,
                                    title: "Câu sai",
                                    iconColor: Colors.red,
                                    bgColor: Colors.red.withOpacity(0.2),
                                  ),
                                  _buildItem(
                                    icon: AppVector.iconTag,
                                    title: "Đánh dấu",
                                    iconColor: Colors.blueGrey,
                                    bgColor: Colors.blueGrey.withOpacity(0.2),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            _buildSectionHeader(),
                            SizedBox(height: 15.h),
                            // _buildCourseToggle(), // Toggle giữa các Khóa học
                            _buildSourceTabs(),
                            SizedBox(height: 20.h),
                            // _buildTopicList(), // Danh sách Topic động
                            _buildCourseCards(),
                            SizedBox(height: 30.h),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: 50.h,
        left: 15.w,
        right: 15.w,
        bottom: 20.h,
      ),
      decoration: const BoxDecoration(
        color: AppColor.priAppbar, // Sử dụng màu từ file config
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: AppColor.textPrimary, size: 28),
            onPressed: widget.onOpenDrawer,
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chào, $_displayName',
                  style: TextStyle(
                    color: AppColor.textPrimary,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Bạn muốn học gì vào hôm nay? Hãy xem ở phía dưới',
                  style: TextStyle(
                    color: AppColor.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Promotion Marquee
  Widget _buildPromotionBanner() {
    return Container(
      height: 38.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(
          0xFFFDF2E9,
        ), // Giữ màu cam nhạt này để làm nổi bật thông báo
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          // 1. Icon Loa cố định
          Icon(Icons.volume_up, color: AppColor.buttonWarning, size: 20.sp),
          SizedBox(width: 10.w),

          // 2. Text chạy Marquee
          Expanded(
            child: Marquee(
              text:
                  "Kỳ thi CCQG sắp diễn ra vào ngày 15/1. Đăng ký ngay để nhận ưu đãi hấp dẫn!   ",
              style: TextStyle(
                color: AppColor.textPrimary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
              scrollAxis: Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.center,
              blankSpace: 50.0,
              velocity: 30.0, // Tốc độ chạy
              pauseAfterRound: const Duration(
                seconds: 2,
              ), // Nghỉ 2s rồi chạy tiếp
              accelerationDuration: const Duration(seconds: 1),
              accelerationCurve: Curves.easeIn,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainFeatureSlider() {
    // final List<String> bannerImages = [
    //   'https://img.freepik.com/free-vector/online-exam-concept-illustration_114360-6345.jpg',
    //   'https://img.freepik.com/free-vector/learning-concept-illustration_114360-1103.jpg',
    //   'https://img.freepik.com/free-vector/education-technology-concept_114360-5621.jpg',
    // ];
    if (_bannersFromJson.isEmpty) {
      return SizedBox(height: 160.h);
    }

    return Stack( // Dùng Stack để chồng các lớp lên nhau
      children: [
        // 1. Lớp dưới cùng: CarouselSlider
        CarouselSlider(
          options: CarouselOptions(
            height: 160.h,
            viewportFraction: 1.0,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            onPageChanged: (index, reason) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
          ),
          items: _bannersFromJson.map((banner) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColor.buttonPrimary,
                borderRadius: BorderRadius.circular(20.r),
                image: DecorationImage(
                  // [MỚI] Lấy imageUrl từ data JSON
                  image: NetworkImage(banner['imageUrl'] ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
            );
          }).toList(),
          // items: bannerImages.map((imageUrl) {
          //   return Container(
          //     width: double.infinity,
          //     decoration: BoxDecoration(
          //       color: AppColor.buttonPrimary,
          //       borderRadius: BorderRadius.circular(20.r),
          //       image: DecorationImage(
          //         image: NetworkImage(imageUrl),
          //         fit: BoxFit.cover,
          //       ),
          //     ),
          //   );
          // }).toList(),
        ),

        // 2. Lớp trên: Animated Indicator
        Positioned(
          bottom: 10.h, // Cách đáy slider 10 đơn vị
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _bannersFromJson.asMap().entries.map((entry) {
              bool isSelected = _currentBannerIndex == entry.key;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSelected ? 22.w : 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.buttonPrimary
                        : Colors.white.withOpacity(0.5), // Đổi sang màu trắng cho dễ nhìn trên nền ảnh
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [ // Thêm đổ bóng nhẹ để nổi bật trên ảnh
                      if(isSelected) BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      )
                    ]
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildItem({
    required String icon,
    required String title,
    required Color iconColor,
    required Color bgColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColor.backgroundPrimary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                icon as String,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                width: 26,
                height: 26,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Section Title
  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Khóa Học Của Tôi",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {}, // Logic xem thêm
          child: Row(
            children: [
              Text(
                "Xem Thêm",
                style: TextStyle(
                  color: AppColor.buttonWarning,
                  fontSize: 13.sp,
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColor.buttonWarning,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSourceTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_sources.length, (index) {
          bool isSelected = _selectedSourceIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSourceIndex = index;
                _filterCoursesBySource(); // Gọi lọc data lại
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 12.w),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFD6E2ED) : Colors.white, // Nền xanh nhạt nếu dc chọn
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.2),
                ),
              ),
              child: Text(
                _sources[index],
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? const Color(0xFF2C3E50) : Colors.grey.shade600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // Danh sách các Khóa học hiển thị dưới dạng Card có hình nền
  Widget _buildCourseCards() {
    if (_displayedCourses.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 20.h),
        child: const Center(
          child: Text("Không có dữ liệu cho mục này."),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _displayedCourses.length,
      separatorBuilder: (_, __) => SizedBox(height: 20.h),
      itemBuilder: (context, index) {
        final course = _displayedCourses[index];
        return _buildSingleCourseCard(course);
      },
    );
  }

  // Layout của 1 Card Khóa học
  Widget _buildSingleCourseCard(dynamic course) {
    return GestureDetector(
      onTap: () {
        // Có thể push qua trang chi tiết, tạm thời chỉ in log
        debugPrint("Tap vào khóa học: ${course['title']}");
      },
      child: Container(
        height: 210.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          image: DecorationImage(
            image: NetworkImage(course['thumbnail'] ?? ''),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Container(
          // Gradient đen dưới đáy để chữ màu trắng nổi lên dễ đọc
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.85),
                Colors.black.withOpacity(0.4),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Đẩy content ra hai đầu
            children: [
              // --- PHẦN TOP: Tag ---
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  course['source'].toString().toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),

              // --- PHẦN BOTTOM: Title + Tags + Giá tiền ---
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (course['category'] != null && course['category'].toString().isNotEmpty) ...[
                    Text(
                      course['category'].toString().toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7), // Màu trắng hơi mờ
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 4.h), // Khoảng cách nhỏ giữa Thể loại và Tiêu đề
                  ],
                  // Title Khóa học
                  Text(
                    course['title'] ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12.h),

                  // Hàng ngang dưới cùng chứa Tags info & Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Các thông tin nhỏ
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6.w,
                          runSpacing: 4.h,
                          children: [
                            Icon(Icons.location_on_outlined, color: Colors.white70, size: 14.sp),
                            Text(
                              course['learningMode'] ?? 'Online',
                              style: TextStyle(color: Colors.white, fontSize: 13.sp),
                            ),
                            _buildDotSeparator(),
                            Text(
                              course['level'] ?? 'Cơ bản',
                              style: TextStyle(color: Colors.white, fontSize: 13.sp),
                            ),
                            _buildDotSeparator(),
                            Text(
                              "bài học", // Cứng theo thiết kế
                              style: TextStyle(color: Colors.white, fontSize: 13.sp),
                            ),
                            _buildDotSeparator(),
                            Text(
                              course['language'] ?? 'Vietnamese',
                              style: TextStyle(color: Colors.white, fontSize: 13.sp),
                            ),
                          ],
                        ),
                      ),

                      // Nút Giá / Liên hệ / FREE
                      Container(
                        margin: EdgeInsets.only(left: 10.w),
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2), // Màu nền mờ
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          course['price'] ?? 'FREE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // Widget chấm tròn nhỏ chia cách các thông tin
  Widget _buildDotSeparator() {
    return Container(
      width: 4.w,
      height: 4.w,
      decoration: const BoxDecoration(
        color: Colors.white60,
        shape: BoxShape.circle,
      ),
    );
  }
}
