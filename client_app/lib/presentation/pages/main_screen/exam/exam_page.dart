import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/course.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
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
  final _examCtrl = ExamController(); // Controller để lấy stream lịch sử

  String _displayName = '';
  bool _loading = true;
  List<Course> _coursesWithExams = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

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
    final title = _loading
        ? 'Hi, ...'
        : 'Hi, ${_displayName.isEmpty ? "User" : _displayName}';
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: AppColor.priAppbar,
        toolbarHeight: 80,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Tự tin làm bài bạn nhé!',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 1,
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _coursesWithExams.isEmpty
                    ? const Center(child: Text('Không có khóa học nào.'))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _coursesWithExams.length,
                        itemBuilder: (context, index) {
                          final course = _coursesWithExams[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: SizedBox(
                              width: 250,
                              child: tagLesson(
                                course.name,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AllExamPage(
                                        courseId: course.id,
                                        courseName: course.name,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Flexible(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Thống kê tuần này",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Sử dụng StreamBuilder để đổ dữ liệu thật vào BoxView
                      StreamBuilder<List<ExamHistory>>(
                        stream: _examCtrl.getAllExamHistoryStream(),
                        builder: (context, snapshot) {
                          final historyList = snapshot.data ?? [];

                          // Logic lọc theo tuần
                          final now = DateTime.now();
                          final startOfWeek = now.subtract(
                            Duration(days: now.weekday - 1),
                          );
                          final beginningOfToday = DateTime(
                            startOfWeek.year,
                            startOfWeek.month,
                            startOfWeek.day,
                          );

                          final weeklyHistory = historyList.where((item) {
                            return item.submissionTime.isAfter(
                              beginningOfToday,
                            );
                          }).toList();

                          // Tính các thông số
                          int totalExams = weeklyHistory.length;
                          int totalCorrect = weeklyHistory.fold(
                            0,
                            (sum, item) => sum + item.correctCount,
                          );
                          int totalMinutes =
                              weeklyHistory.fold(
                                0,
                                (sum, item) => sum + item.timeTakenSeconds,
                              ) ~/
                              60;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              boxView(
                                AppColor.buttonprimaryCol,
                                AppVector.iconDone,
                                "Bài tập\nĐã làm",
                                value: totalExams.toString(),
                              ),
                              boxView(
                                AppColor.buttomSecondCol,
                                AppVector.iconQuestion,
                                "Câu hỏi\nLàm đúng",
                                value: totalCorrect.toString(),
                              ),
                              boxView(
                                AppColor.buttomThirdCol,
                                AppVector.iconOclock,
                                "Thời gian\n  Đã làm",
                                value: totalMinutes.toString(),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // GIỮ NGUYÊN GIAO DIỆN BOXVIEW NHƯ CODE SAU CỦA BẠN
  Widget boxView(Color? color, String icon, String text, {String value = "0"}) {
    return Container(
      width: 105,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color?.withOpacity(0.1) ?? Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              icon,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                color ?? Colors.black,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // GIỮ NGUYÊN GIAO DIỆN TAGLESSON NHƯ CODE SAU CỦA BẠN
  Widget tagLesson(String courses, {VoidCallback? onTap}) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(bottom: 10),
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Container(
              height: 120,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Center(
                child: Icon(
                  Icons.class_outlined,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "BÀI KIỂM TRA",
                    style: TextStyle(
                      color: AppColor.buttonprimaryCol,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          courses,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColor.buttomSecondCol.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColor.buttomSecondCol,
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
}
