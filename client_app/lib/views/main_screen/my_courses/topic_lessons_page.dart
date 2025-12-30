import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/models/topic.model.dart';
import 'package:client_app/models/lesson.model.dart';
import 'package:client_app/views/main_screen/my_courses/lesson_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
        print('⚠️ Widget không còn mounted, bỏ qua setState');
        return;
      }
      
      print('UI: Nhận được ${lessons.length} bài học từ controller');
      
      setState(() {
        _lessons = lessons;
        _loading = false;
      });
      
      // print('📱 UI: Đã cập nhật state với ${_lessons.length} bài học');
      // print('═══════════════════════════════════════════════════════');
    } catch (e, stackTrace) {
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
                        AppColor.buttomSecondCol.withOpacity(0.1),
                        AppColor.buttomSecondCol.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColor.buttomSecondCol.withOpacity(0.3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.buttomSecondCol.withOpacity(0.1),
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
                              color: AppColor.buttomSecondCol.withOpacity(0.2),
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
              Expanded(
                child: _buildLessonsList(),
              ),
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
            Text(
              'Lỗi: $_error',
              style: const TextStyle(color: Colors.red),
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
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        // Navigate sang màn hình chi tiết bài học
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
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColor.buttomSecondCol.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Số thứ tự bài học
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColor.buttomSecondCol,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$lessonNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Tên bài học
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.name,
                    style: TextStyle(
                      color: AppColor.buttomThirdCol,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (lesson.videoUrl != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.play_circle_outline,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Có video',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Icon mũi tên
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}

