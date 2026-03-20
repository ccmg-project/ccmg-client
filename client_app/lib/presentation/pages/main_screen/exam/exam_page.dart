import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/course.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/models/course.model.dart';
import 'package:client_app/models/exam_history.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/all_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  final _userCtrl = UserController();
  final _courseCtrl = CourseController();
  final _examCtrl = ExamController();

  String _displayName = '';
  bool _loading = true;
  List<Course> _coursesWithExams = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await _userCtrl.getDisplayName();
    final courses = await _courseCtrl.getCoursesWithExams();

    if (!mounted) return;

    setState(() {
      _displayName = (name ?? 'Guest').trim();
      _coursesWithExams = courses;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title =
        _loading ? 'Hi...' : 'Hi, ${_displayName.isEmpty ? "User" : _displayName}';

    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
        ),
        backgroundColor: AppColor.background,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// COURSES
            SizedBox(
              height: 180,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _coursesWithExams.length,
                      itemBuilder: (_, i) {
                        final c = _coursesWithExams[i];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: tagLesson(
                            c.name,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AllExamPage(
                                  courseId: c.id,
                                  courseName: c.name,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 20),

            /// STATS
            StreamBuilder<List<ExamHistory>>(
              stream: _examCtrl.getAllExamHistoryStream(),
              builder: (_, snap) {
                final list = snap.data ?? [];

                int total = list.length;
                int correct =
                    list.fold(0, (s, e) => s + e.correctCount);
                int minutes =
                    list.fold(0, (s, e) => s + e.timeTakenSeconds) ~/ 60;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    boxView(
                      AppColor.buttonprimaryCol,
                      AppVector.iconDone,
                      "Đã làm",
                      value: "$total",
                    ),
                    boxView(
                      AppColor.buttomSecondCol,
                      AppVector.iconQuestion,
                      "Đúng",
                      value: "$correct",
                    ),
                    boxView(
                      AppColor.textSecondCol,
                      AppVector.iconOclock,
                      "Phút",
                      value: "$minutes",
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget boxView(Color color, String icon, String text,
      {String value = "0"}) {
    return Container(
      width: 100,
      height: 130,
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: SvgPicture.asset(
              icon,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 10),
          Text(value,
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: color)),
          Text(text,
              style: const TextStyle(color: AppColor.textSecondCol)),
        ],
      ),
    );
  }

  Widget tagLesson(String name, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            name,
            style: const TextStyle(
              color: AppColor.textpriCol,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}