import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/models/course.model.dart';
import 'package:client_app/models/topic.model.dart';
import 'package:client_app/views/main_screen/my_courses/topic_lessons_page.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  final _courseCtrl = CourseController();

  int _selectedCourseIndex = 0;
  bool _loadingCourses = true;
  bool _loadingTopics = false;
  String? _error;
  List<Course> _courses = [];
  List<Topic> _topics = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _loadingCourses = true;
      _error = null;
    });

    try {
      final courses = await _courseCtrl.getAllCourses();
      if (!mounted) return;

      setState(() {
        _courses = courses;
        _loadingCourses = false;
      });
      if (_courses.isNotEmpty) {
        _selectedCourseIndex = 0;
        await _loadTopicsForSelectedCourse();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingCourses = false;
      });
    }
  }

  Future<void> _loadTopicsForSelectedCourse() async {
    if (_courses.isEmpty) return;

    final course = _courses[_selectedCourseIndex];

    setState(() {
      _loadingTopics = true;
    });

    try {
      final topics = await _courseCtrl.getTopicsByCourse(course.id);
      if (!mounted) return;
      setState(() {
        _topics = topics;
        _loadingTopics = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingTopics = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasCourses = _courses.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        automaticallyImplyLeading: false, // Tắt nút back mặc định nếu có
        title: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Khóa học của tôi',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 24, // Kích thước lớn hơn
                ),
              ),
              // Có thể bỏ nút Search nếu không cần thiết, hoặc style lại
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(height: 40, child: _buildCourseChips()),
              const SizedBox(height: 20),

              Expanded(child: _buildTopicsBody(hasCourses)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseChips() {
    if (_loadingCourses) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_courses.isEmpty) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text('Chưa có khóa học nào trong Firestore'),
      );
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _courses.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (context, i) {
        final selected = i == _selectedCourseIndex;
        final courseName = _courses[i].name; // 👈 TÊN KHÓA HỌC TỪ FIREBASE

        return TextButton(
          onPressed: () async {
            setState(() {
              _selectedCourseIndex = i;
            });
            await _loadTopicsForSelectedCourse(); // load topics của course đang chọn
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color:
                  selected
                      ? const Color(0xFFD6E4FF) // Xanh nhạt giống Home Page
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: selected ? null : Border.all(color: Colors.grey.shade300),
            ),
            child: Text(
              courseName,
              style: TextStyle(
                color: selected ? const Color(0xFF21409A) : Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopicsBody(bool hasCourses) {
    if (!hasCourses) {
      return const Center(
        child: Text(
          'Hãy tạo ít nhất 1 khóa học trong Firestore (collection "courses")',
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_loadingTopics) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _topics.isEmpty) {
      return Center(
        child: Text('Lỗi: $_error', style: const TextStyle(color: Colors.red)),
      );
    }

    if (_topics.isEmpty) {
      return const Center(child: Text('Khóa học này hiện chưa có topic nào'));
    }

    return RefreshIndicator(
      onRefresh: _loadTopicsForSelectedCourse,
      child: ListView.separated(
        itemCount: _topics.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final topic = _topics[index];
          return _topicCard(topic);
        },
      ),
    );
  }

  Widget _topicCard(Topic topic) {
    final course = _courses[_selectedCourseIndex];
    String formatDateBasic(DateTime? dt) {
      if (dt == null) return 'Chưa có ngày tạo';
      final d = dt.toLocal();
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = d.year.toString();
      return '$day/$month/$year';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => TopicLessonsPage(
                    courseId: course.id,
                    courseName: course.name,
                    topic: topic,
                  ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. IMAGE (Top Half)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Container(
                height: 160,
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
                            size: 50,
                          ),
                        ),
              ),
            ),

            // 2. CONTENT (Bottom Half)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        course.name.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFFF6B00), // Orange label
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatDateBasic(topic.createdAt),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    topic.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      // Nút Học Ngay
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => TopicLessonsPage(
                                    courseId: course.id,
                                    courseName: course.name,
                                    topic: topic,
                                  ),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          "Học ngay",
                          style: TextStyle(
                            color: AppColor.buttonprimaryCol,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          showRemoveBottomSheet(
                            context,
                            message: "Bạn muốn xóa topic này khỏi khóa học?",
                          );
                        },
                        icon: SvgPicture.asset(
                          AppVector.iconTag,
                          colorFilter: ColorFilter.mode(
                            Colors.grey,
                            BlendMode.srcIn,
                          ),
                        ), // Assuming iconTag is the trash/remove icon or similar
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
}
