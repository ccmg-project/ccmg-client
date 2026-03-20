// 🔥 FIXED VERSION

import 'package:carousel_slider/carousel_slider.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/course.model.dart';
import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/models/course.model.dart';
import 'package:client_app/models/topic.model.dart';
import 'package:client_app/presentation/pages/main_screen/my_courses/topic_lessons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

  List<Course> _courses = [];
  List<Topic> _topics = [];

  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await _userCtrl.getDisplayName();
    final courses = await _courseCtrl.getAllCourses();

    List<Topic> topics = [];
    if (courses.isNotEmpty) {
      topics = await _courseCtrl.getTopicsByCourse(courses.first.id);
    }

    if (!mounted) return;

    setState(() {
      _displayName = (name ?? 'User');
      _courses = courses;
      _topics = topics;
      _loading = false;
    });
  }

  Future<void> _loadTopics(String id) async {
    final t = await _courseCtrl.getTopicsByCourse(id);
    if (!mounted) return;
    setState(() => _topics = t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _banner(),
                        const SizedBox(height: 20),
                        _courseToggle(),
                        const SizedBox(height: 20),
                        _topicList(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
      color: AppColor.background,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: AppColor.textpriCol),
            onPressed: widget.onOpenDrawer,
          ),
          Expanded(
            child: Text(
              "Chào, $_displayName",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.textpriCol,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _banner() {
    final images = [
      'https://img.freepik.com/free-vector/online-exam-concept-illustration_114360-6345.jpg',
      'https://img.freepik.com/free-vector/learning-concept-illustration_114360-1103.jpg',
    ];

    return CarouselSlider(
      options: CarouselOptions(
        height: 150,
        autoPlay: true,
        onPageChanged: (i, _) => setState(() => _bannerIndex = i),
      ),
      items: images
          .map(
            (e) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(e),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _courseToggle() {
    return Row(
      children: List.generate(_courses.length, (i) {
        final selected = _selectedCourseIndex == i;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => _selectedCourseIndex = i);
              _loadTopics(_courses[i].id);
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selected
                    ? AppColor.buttonprimaryCol.withOpacity(0.1)
                    : AppColor.white,
              ),
              child: Center(
                child: Text(
                  _courses[i].name,
                  style: TextStyle(
                    color: selected
                        ? AppColor.buttonprimaryCol
                        : AppColor.textSecondCol,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _topicList() {
    return Column(
      children: _topics.map((t) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(
              t.name,
              style: const TextStyle(color: AppColor.textpriCol),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopicLessonsPage(
                    courseId: _courses[_selectedCourseIndex].id,
                    courseName: _courses[_selectedCourseIndex].name,
                    topic: t,
                  ),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}