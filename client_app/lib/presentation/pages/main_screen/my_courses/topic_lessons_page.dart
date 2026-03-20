import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/models/lesson.model.dart';
import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/models/topic.model.dart';
import 'package:client_app/models/lesson.model.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/lesson_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TopicLessonsPage extends StatefulWidget {
  final String courseId;
  final String courseName;
  final Topic topic;

  const TopicLessonsPage({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.topic,
  });

  @override
  State<TopicLessonsPage> createState() => _TopicLessonsPageState();
}

class _TopicLessonsPageState extends State<TopicLessonsPage> {
  final _courseCtrl = CourseController();
  bool _loading = true;
  String? _error;
  List<Lesson> _lessons = [];

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // print('═══════════════════════════════════════════════════════');
      // print('🚀 UI: Bắt đầu tải lessons');
      // print('📱 Topic Name: ${widget.topic.name}');
      // print('📱 Topic ID: ${widget.topic.id}');
      // print('📱 Course Name: ${widget.courseName}');
      // print('📱 Course ID: ${widget.courseId}');
      // print('═══════════════════════════════════════════════════════');

      final lessons = await _courseCtrl.getLessonsByTopic(
        courseId: widget.courseId,
        topicId: widget.topic.id,
      );

      if (!mounted) {
        debugPrint('⚠️ Widget không còn mounted, bỏ qua setState');
        return;
      }

      debugPrint('UI: Nhận được ${lessons.length} bài học từ controller');

      setState(() {
        _lessons = lessons;
        _loading = false;
      });

      // print('📱 UI: Đã cập nhật state với ${_lessons.length} bài học');
      // print('═══════════════════════════════════════════════════════');
    } catch (e) {
      // print('═══════════════════════════════════════════════════════');
      // print('❌ UI: LỖI KHI TẢI LESSONS');
      // print('❌ Error: $e');
      // print('📚 Stack trace: $stackTrace');
      // print('═══════════════════════════════════════════════════════');

      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Kiểm tra description
    // print('📱 ChapterLessonsPage - Topic description: "${widget.topic.description}"');
    // print('📱 ChapterLessonsPage - Description isEmpty: ${widget.topic.description.isEmpty}');
    // print('📱 ChapterLessonsPage - Description length: ${widget.topic.description.length}');

    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.topic.name,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            Text(
              widget.courseName,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mô tả topic - Cải thiện giao diện
              // Hiển thị description nếu có (không empty và không null)
              if (widget.topic.description.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(top: 16, bottom: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColor.buttomSecondCol.withValues(alpha: 0.1),
                        AppColor.buttomSecondCol.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColor.buttomSecondCol.withValues(alpha: 0.3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.buttomSecondCol.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColor.buttomSecondCol.withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.info_outline,
                              color: AppColor.buttomSecondCol,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Mô tả chương',
                              style: TextStyle(
                                color: AppColor.buttomSecondCol,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.topic.description,
                        style: TextStyle(
                          color: AppColor.textpriCol,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              // Tiêu đề danh sách bài học
              Row(
                children: [
                  Icon(
                    Icons.menu_book,
                    color: AppColor.buttomThirdCol,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Danh sách bài học',
                    style: TextStyle(
                      color: AppColor.buttomThirdCol,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Danh sách bài học
              Expanded(child: _buildLessonsList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonsList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _lessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Lỗi: $_error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLessons,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_lessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Topic này hiện chưa có bài học nào',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadLessons,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLessons,
      child: ListView.separated(
        itemCount: _lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final lesson = _lessons[index];
          return _lessonCard(lesson, index + 1);
        },
      ),
    );
  }

  Widget _lessonCard(Lesson lesson, int lessonNumber) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LessonDetailPage(
                courseId: widget.courseId,
                courseName: widget.courseName,
                topic: widget.topic,
                lesson: lesson,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.buttonprimaryCol.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      "Bài $lessonNumber",
                      style: TextStyle(
                        color: AppColor.buttonprimaryCol,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      lesson.name,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColor.textpriCol.withOpacity(0.7),
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Icon video frame
                  if (lesson.videoUrl != null)
                    Icon(
                      Icons.play_circle_fill,
                      color: AppColor.buttomSecondCol,
                      size: 20.sp,
                    ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                lesson.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColor.textpriCol,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12.h),
              // Thanh tiến độ giả lập (để giống Essay)
              ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: LinearProgressIndicator(
                  value: 0, // Chưa có progress
                  minHeight: 4.h,
                  backgroundColor: Colors.grey[100],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColor.buttonprimaryCol,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
