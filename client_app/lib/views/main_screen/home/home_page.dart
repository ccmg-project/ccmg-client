import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/models/course.model.dart';

import 'package:client_app/views/main_screen/my_courses/topic_lessons_page.dart';
import 'package:client_app/widget/home/announcement_ticker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/models/topic.model.dart';

class HomePage extends StatefulWidget {
  final void Function()? onOpenDrawer;

  const HomePage({super.key, this.onOpenDrawer});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Biến trạng thái
  int _selectedTopicIndex =
      0; // Index của Chủ đề/Bài học được chọn trong danh sách lọc
  String _displayName = ''; // Tên người dùng hiển thị
  bool _loading = true; // Cờ trạng thái tải dữ liệu

  // Controllers
  final _userCtrl = UserController();
  final _courseCtrl = CourseController();

  // Dữ liệu từ Firebase
  List<Course> _danhSachKhoaHoc = []; // Lưu trữ tất cả Khóa học
  // ✅ THAY ĐỔI: Lưu trữ TOÀN BỘ đối tượng Topic của Khóa học hiện tại
  List<Topic> _tatCaChuDeHienTai = [];

  // Trạng thái cho việc chọn Khóa học
  int _selectedCourseIndex = 0;

  @override
  void initState() {
    super.initState();
    _taiDuLieu();
  }

  Future<void> _taiDuLieu() async {
    setState(() {
      _loading = true;
    });

    try {
      final name = await _userCtrl.getDisplayName();
      final courses = await _courseCtrl.getAllCourses();

      List<Topic> topics = [];
      if (courses.isNotEmpty) {
        final firstCourseId = courses.first.id;
        // Tải Topics cho khóa học đầu tiên
        topics = await _courseCtrl.getTopicsByCourse(firstCourseId);
      }

      if (!mounted) return;

      setState(() {
        _displayName = (name ?? 'Khách').trim();
        _danhSachKhoaHoc = courses;
        _tatCaChuDeHienTai = topics; // ✅ Lưu đối tượng Topic
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        debugPrint('Lỗi tải dữ liệu: $e');
      });
    }
  }

  // Hàm tải Topics khi người dùng chọn Khóa học mới
  Future<void> _taiChuDeTheoKhoaHoc(String courseId) async {
    final topics = await _courseCtrl.getTopicsByCourse(courseId);

    if (!mounted) return;

    setState(() {
      _tatCaChuDeHienTai = topics; // ✅ Lưu đối tượng Topic
      _selectedTopicIndex = 0; // Đặt lại index Topic/Bài học
    });
  }

  Widget _buildAppBarContent(BuildContext context, bool isDrawerOpen) {
    final title =
        _loading
            ? 'Chào, ...'
            : 'Chào, ${_displayName.isEmpty ? "Người dùng" : _displayName}';

    return Row(
      children: [
        SizedBox(width: 20.w),
        Expanded(
          // ✅ Thêm Expanded để tránh overflow ngang
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                maxLines: 1, // ✅ Giới hạn dòng
                overflow: TextOverflow.ellipsis, // ✅ Thêm ellipsis nếu quá dài
              ),
              SizedBox(height: 5.h),
              Text(
                'Hôm nay bạn muốn học gì?',
                style: TextStyle(fontSize: 13.sp, color: Colors.black54),
                maxLines: 1, // ✅ Giới hạn dòng
                overflow: TextOverflow.ellipsis, // ✅ Thêm ellipsis nếu quá dài
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: widget.onOpenDrawer,
          icon: const Icon(Icons.menu, color: Colors.black),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    if (_loading && _danhSachKhoaHoc.isEmpty) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (!_loading && _danhSachKhoaHoc.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text('Không có Khóa học nào.')),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Text(
              "Khóa học",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height:
              40.h, // ✅ Tăng height từ 28 lên 40 để phù hợp với minimumSize và tránh overflow
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _danhSachKhoaHoc.length,
            separatorBuilder: (_, __) => const SizedBox(width: 20),
            itemBuilder: (context, i) {
              final selected = i == _selectedCourseIndex;
              final course = _danhSachKhoaHoc[i];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCourseIndex = i;
                  });
                  _taiChuDeTheoKhoaHoc(course.id);
                },
                child: Column(
                  children: [
                    Text(
                      course.name,
                      style: TextStyle(
                        color:
                            selected ? AppColor.buttonprimaryCol : Colors.grey,
                        fontSize: 15.sp,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (selected)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        height: 3,
                        width: 40, // Width của line indicator
                        color: AppColor.buttonprimaryCol,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLessonSelector() {
    if (_loading) {
      return const SizedBox.shrink(); // Ẩn khi đang tải
    }

    // Tạo danh sách tên Chủ đề duy nhất từ _tatCaChuDeHienTai
    // Ví dụ: ["Topic 1", "Topic 1", "Topic 2"] -> ["Topic 1", "Topic 2"]
    final List<String> tenChuDeDuyNhat =
        _tatCaChuDeHienTai
            .map((t) => t.name)
            .toSet() // Lấy các phần tử duy nhất
            .toList();

    if (tenChuDeDuyNhat.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'Khóa học này chưa có chủ đề.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            const Text(
              "Chủ đề",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: Text(
                'Xem tất cả',
                style: TextStyle(color: AppColor.buttonprimaryCol),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height:
              40.h, // ✅ Tăng height từ 28 lên 40 để phù hợp với minimumSize và tránh overflow
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tenChuDeDuyNhat.length, // ✅ Dùng danh sách tên DUY NHẤT
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final selected = i == _selectedTopicIndex;
              final topicName = tenChuDeDuyNhat[i]; // Tên Chủ đề duy nhất

              return GestureDetector(
                onTap: () => setState(() => _selectedTopicIndex = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                        selected
                            ? const Color(0xFFD6E4FF)
                            : Colors.transparent, // Màu xanh nhạt khi chọn
                    borderRadius: BorderRadius.circular(20),
                    // border: Border.all(color: selected ? Colors.blue : Colors.transparent)
                  ),
                  child: Center(
                    child: Text(
                      topicName,
                      style: TextStyle(
                        color: selected ? const Color(0xFF21409A) : Colors.grey,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCourseCard({
    required String courseName,
    required String topicName,
    required Topic topic,
    required void Function() onTap,
  }) {
    return Container(
      width: 280.w, // Tăng width để chứa đủ nội dung
      margin: const EdgeInsets.only(
        bottom: 10,
      ), // Margin bottom để tránh bóng bị cắt
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: Container(
                height: 140.h,
                width: double.infinity,
                color: Colors.black,
                child:
                    topic.imageUrl != null && topic.imageUrl!.isNotEmpty
                        ? Image.network(
                          topic.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  color: Colors.white,
                                ),
                              ),
                        )
                        : const Center(
                          child: Icon(
                            Icons.book,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
              ),
            ),

            // CONTENT
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    courseName.toUpperCase(), // "KIẾN THỨC CƠ SỞ"
                    style: TextStyle(
                      color: const Color(0xFFFF6B00), // Màu cam
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topicName,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // PROGRESS BAR + BUTTON
                  Row(
                    children: [
                      TextButton(
                        onPressed: onTap,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          "Học ngay",
                          style: TextStyle(
                            color: AppColor.buttonprimaryCol,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarCircle(Color color) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }

  Widget _buildContinueLearning(Topic? topic) {
    if (topic == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tiếp tục học",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: const Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6E4FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.play_circle_fill,
                  color: AppColor.buttonprimaryCol,
                  size: 30,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: 0.45, // Mock value
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        const Color(0xFF00C853),
                      ),
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "45%",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureBanner() => Container(
    height: 180.h,
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColor.buttonprimaryCol,
      borderRadius: BorderRadius.all(Radius.circular(15.r)),
      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
    ),
    child: Stack(
      children: [
        Positioned(
          bottom: 0,
          right: 0,
          child: Opacity(
            opacity: 0.2,
            child: SvgPicture.asset(
              AppVector.iconTag,
              height: 100.h,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Khóa học ưu đãi hôm nay!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w300,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 8.h),
              Text(
                'Flutter Developer Pro\nGiảm 50%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.buttomSecondCol,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  'Xem ngay',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold.maybeOf(context);
    final bool isDrawerOpen = scaffold?.isDrawerOpen ?? false;

    // 1. Xác định tên Khóa học cha
    final String currentCourseName =
        _danhSachKhoaHoc.isNotEmpty
            ? _danhSachKhoaHoc[_selectedCourseIndex].name
            : 'Không có Khóa học';

    // 2. Lấy danh sách TÊN Chủ đề DUY NHẤT để tìm Tên Chủ đề được chọn
    final List<String> tenChuDeDuyNhat =
        _tatCaChuDeHienTai.map((t) => t.name).toSet().toList();

    // 3. Xác định Tên Chủ đề đang được chọn (dựa trên index của danh sách TÊN DUY NHẤT)
    final String tenChuDeDuocChon =
        tenChuDeDuyNhat.isNotEmpty &&
                _selectedTopicIndex < tenChuDeDuyNhat.length
            ? tenChuDeDuyNhat[_selectedTopicIndex]
            : '';

    // 4. LỌC danh sách TẤT CẢ Chủ đề để chỉ lấy những Chủ đề có tên khớp
    final List<Topic> chuDeDaLoc =
        _tatCaChuDeHienTai
            .where((topic) => topic.name == tenChuDeDuocChon)
            .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          toolbarHeight: 100.h,
          title: _buildAppBarContent(context, isDrawerOpen),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Căn chỉnh trái
                children: [
                  const AnnouncementTicker(), // Thanh thông báo
                  SizedBox(height: 10.h),
                  _buildFeatureBanner(),

                  const SizedBox(height: 10),
                  _buildCategorySelector(),

                  const SizedBox(height: 20),
                  _buildLessonSelector(),

                  const SizedBox(height: 20),

                  // HIỂN THỊ DANH SÁCH THẺ ĐÃ LỌC
                  // HIỂN THỊ DANH SÁCH THẺ ĐÃ LỌC
                  if (chuDeDaLoc.isEmpty && !_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Không có nội dung cho chủ đề đã chọn.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),

                  if (chuDeDaLoc.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 290.h, // Tăng chiều cao để chứa hết Card mới
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: chuDeDaLoc.length,
                            separatorBuilder:
                                (context, index) => SizedBox(width: 15.w),
                            padding: const EdgeInsets.only(
                              bottom: 10,
                              left: 2,
                              right: 2,
                            ), // Padding cho shadow không bị cắt
                            itemBuilder: (context, index) {
                              final topicDaLoc = chuDeDaLoc[index];

                              // Lấy courseName tương ứng nếu cần chính xác hơn thì phải query từ ID,
                              // nhưng ở đây tạm dùng currentCourseName đã có logic ở trên
                              return _buildCourseCard(
                                courseName: currentCourseName,
                                topicName: topicDaLoc.name,
                                topic: topicDaLoc,
                                onTap: () {
                                  final course =
                                      _danhSachKhoaHoc[_selectedCourseIndex];
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => TopicLessonsPage(
                                            courseId: course.id,
                                            courseName: course.name,
                                            topic: topicDaLoc,
                                          ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 20),

                  // NEW: Continue Learning Section
                  if (_tatCaChuDeHienTai.isNotEmpty)
                    _buildContinueLearning(
                      _tatCaChuDeHienTai.first,
                    ), // Show first topic as example

                  const SizedBox(height: 40), // Bottom spacer
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
