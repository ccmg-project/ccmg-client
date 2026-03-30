import 'package:carousel_slider/carousel_slider.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/course.model.dart';
import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/topic_lessons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:marquee/marquee.dart';

class HomePage extends StatefulWidget {
  final void Function()? onOpenDrawer;
  const HomePage({super.key, this.onOpenDrawer});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedCourseIndex = 0;
  String _displayName = '';
  bool _loading = true;

  final _userCtrl = UserController();
  final _courseCtrl = CourseController();

  List<Course> _danhSachKhoaHoc = [];
  List<Topic> _tatCaChuDeHienTai = [];

  int _currentBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _taiDuLieu();
  }

  Future<void> _taiDuLieu() async {
    setState(() => _loading = true);
    try {
      final name = await _userCtrl.getDisplayName();
      final courses = await _courseCtrl.getAllCourses();

      List<Topic> topics = [];
      if (courses.isNotEmpty) {
        topics = await _courseCtrl.getTopicsByCourse(courses.first.id);
      }

      if (!mounted) return;
      setState(() {
        _displayName = (name ?? 'Người dùng').trim();
        _danhSachKhoaHoc = courses;
        _tatCaChuDeHienTai = topics;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _taiChuDeTheoKhoaHoc(String courseId) async {
    final topics = await _courseCtrl.getTopicsByCourse(courseId);
    if (!mounted) return;
    setState(() {
      _tatCaChuDeHienTai = topics;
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
                            _buildCourseToggle(), // Toggle giữa các Khóa học
                            SizedBox(height: 20.h),
                            _buildTopicList(), // Danh sách Topic động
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
    final List<String> bannerImages = [
      'https://img.freepik.com/free-vector/online-exam-concept-illustration_114360-6345.jpg',
      'https://img.freepik.com/free-vector/learning-concept-illustration_114360-1103.jpg',
      'https://img.freepik.com/free-vector/education-technology-concept_114360-5621.jpg',
    ];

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
          items: bannerImages.map((imageUrl) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColor.buttonPrimary,
                borderRadius: BorderRadius.circular(20.r),
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            );
          }).toList(),
        ),

        // 2. Lớp trên: Animated Indicator
        Positioned(
          bottom: 10.h, // Cách đáy slider 10 đơn vị
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: bannerImages.asMap().entries.map((entry) {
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
          "Chủ Đề Của Tôi",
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

  // Category Toggle
  Widget _buildCourseToggle() {
    if (_danhSachKhoaHoc.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColor.divider,
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Row(
        children: List.generate(_danhSachKhoaHoc.length, (index) {
          bool isSelected = _selectedCourseIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedCourseIndex = index);
                _taiChuDeTheoKhoaHoc(_danhSachKhoaHoc[index].id);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColor.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    _danhSachKhoaHoc[index].name,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColor.textPrimary
                          : AppColor.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // Topic List
  Widget _buildTopicList() {
    if (_tatCaChuDeHienTai.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 20.h),
        child: const Center(
          child: Text("Chưa có chủ đề nào trong khóa học này."),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _tatCaChuDeHienTai.length,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final topic = _tatCaChuDeHienTai[index];

        // Sau này thay 'topic.status' bằng trường dữ liệu thật từ Firebase
        String statusText = "Chưa Học";
        Color bgColor = AppColor.statusNotStarted;
        Color textColor = AppColor.textNotStarted;

        // Ví dụ logic thực tế:
        // if (topic.isCompleted) { ... } else if (topic.isStarted) { ... }
        if (index == 0) {
          // Demo bài đầu tiên là Đang học
          statusText = "Đang Học";
          bgColor = AppColor.statusLearning;
          textColor = AppColor.textLearning;
        } else if (index == 1 || index == 2) {
          // Demo bài tiếp theo là Đã học
          statusText = "Đã Học";
          bgColor = AppColor.statusCompleted;
          textColor = AppColor.textCompleted;
        }

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => TopicLessonsPage(
                  courseId: _danhSachKhoaHoc[_selectedCourseIndex].id,
                  courseName: _danhSachKhoaHoc[_selectedCourseIndex].name,
                  topic: topic,
                ),
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColor.surface,
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Row(
              children: [
                // Số thứ tự
                Container(
                  width: 45.w,
                  height: 45.w,
                  decoration: BoxDecoration(
                    color: AppColor.appBackground,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Text(
                      (index + 1).toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColor.textDisabled,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 15.w),
                // Tên Topic
                Expanded(
                  child: Text(
                    topic.name,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColor.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 10.w),
                Container(
                  width: 85.w,
                  height: 21.h,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Center(
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: textColor,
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
}
