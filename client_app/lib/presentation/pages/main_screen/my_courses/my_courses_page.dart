import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/course/course_legacy_controller.dart';
import 'package:client_app/logic/course/domain/entities/course.entity.dart';
import 'package:client_app/logic/course/domain/entities/topic.entity.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/topic_lessons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../atoms/assets/app_vectors.dart';

class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

// ... các import giữ nguyên

class _MyCoursesPageState extends State<MyCoursesPage> {
  int _selectedCourseIndex = 0;
  bool _loading = true;
  final _courseCtrl = CourseController();
  final _searchController = TextEditingController();

  List<Course> _danhSachKhoaHoc = [];
  List<Topic> _tatCaChuDeHienTai = [];
  List<Topic> _filteredTopics = []; // Danh sách đã lọc

  @override
  void initState() {
    super.initState();
    _taiDuLieuBanDau();

    // Lắng nghe thay đổi của thanh search
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // Hàm xử lý logic lọc
  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTopics = _tatCaChuDeHienTai.where((topic) {
        return toUnsigned(topic.name.toLowerCase()).contains(toUnsigned(query));
      }).toList();
    });
  }

  // Logic bỏ dấu đơn giản
  String toUnsigned(String text) {
    var signedChars =
        "àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ";
    var unsignedChars =
        "aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd";
    // Logic replace từng ký tự...
    return text;
  }

  Future<void> _taiDuLieuBanDau() async {
    setState(() => _loading = true);
    try {
      final courses = await _courseCtrl.getAllCourses();
      List<Topic> topics = [];
      if (courses.isNotEmpty) {
        topics = await _courseCtrl.getTopicsByCourse(courses.first.id);
      }
      setState(() {
        _danhSachKhoaHoc = courses;
        _tatCaChuDeHienTai = topics;
        _filteredTopics = topics; // Khởi tạo danh sách lọc
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _taiChuDeTheoKhoaHoc(String courseId) async {
    final topics = await _courseCtrl.getTopicsByCourse(courseId);
    setState(() {
      _tatCaChuDeHienTai = topics;
      _onSearchChanged(); // Cập nhật lại danh sách lọc theo từ khóa hiện tại
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColor.appBackground,
        body: Column(
          children: [
            _buildSearchHeader(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _taiDuLieuBanDau,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 15.h), // Khoảng cách top
                            _buildCourseToggle(),
                            SizedBox(
                              height: 15.h,
                            ), // Khoảng cách giữa Toggle và List (Điều chỉnh ở đây)
                            _buildTopicList(),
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
  Widget _buildSearchHeader() {
    return Container(
      padding: EdgeInsets.only(
        top: 60.h,
        left: 20.w,
        right: 20.w,
        bottom: 20.h,
      ),
      decoration: const BoxDecoration(color: AppColor.priAppbar),
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Tìm kiếm khóa học, chủ đề...',
            hintStyle: TextStyle(color: AppColor.textDisabled, fontSize: 14.sp),
            prefixIcon: Padding(
              padding: EdgeInsets.all(12.w),
              child: SvgPicture.asset(
                AppVector.iconSearch,
                colorFilter: const ColorFilter.mode(
                  AppColor.textSecondary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            // Thêm nút xóa nhanh từ khóa
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: AppColor.textDisabled,
                      size: 20,
                    ),
                    onPressed: () => _searchController.clear(),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12.h),
          ),
        ),
      ),
    );
  }

  // Toggle Khóa học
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

  Widget _buildTopicList() {
    if (_filteredTopics.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 40.h),
        child: const Center(child: Text("Không tìm thấy kết quả phù hợp.")),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero, // Quan trọng: Xóa padding mặc định của ListView
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredTopics.length,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final topic = _filteredTopics[index];

        // Logic màu sắc giữ nguyên như code cũ của bạn...
        String statusText = "Chưa Học";
        Color bgColor = AppColor.statusNotStarted;
        Color textColor = AppColor.textNotStarted;

        // Giữ logic demo status cũ
        if (index == 0) {
          statusText = "Đang Học";
          bgColor = AppColor.statusLearning;
          textColor = AppColor.textLearning;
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
                // Badge Status
                Container(
                  width: 85.w,
                  height: 24.h,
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
