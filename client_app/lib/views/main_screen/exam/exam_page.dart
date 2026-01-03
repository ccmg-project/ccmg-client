import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/models/course.model.dart';
import 'package:client_app/views/main_screen/exam/all_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

import '../../../controllers/exam.controller.dart';
import '../../../models/exam_history.model.dart';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  final _examCtrl = ExamController();
  final _userCtrl = UserController();
  final _courseCtrl = CourseController();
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
    final coursesFuture = _courseCtrl.getCoursesWithExams();
    final courses = await coursesFuture;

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

        backgroundColor: Colors.transparent,
        toolbarHeight: 100,
        title: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.black)),
              SizedBox(height: 10),
              Text(
                'What Would you like to learn Today?\nSearch Below.',
                style: TextStyle(fontSize: 13, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 1,
                child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _coursesWithExams.isEmpty
                ? const Center(child: Text('Không có khóa học nào có bài thi.'))
                : ListView.builder( 
                    scrollDirection: Axis.horizontal,
                    itemCount: _coursesWithExams.length,
                    itemBuilder: (context, index) {
                      final course = _coursesWithExams[index];
                      return Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: SizedBox(
                          width: 250,
                          child: tagLesson(
                            course.name,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AllExamPage(courseId: course.id),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                
                // Row(
                //   children: [
                //     SizedBox(
                //       width: 250,
                //       child: tagLesson(
                //         'Khoá học số 2',
                //         onTap: () {
                //           Navigator.push(
                //             context,
                //             MaterialPageRoute(
                //               builder: (context) => AllExamPage(courses: ''),
                //             ),
                //           );
                //           print('1');
                //         },
                //       ),
                //     ),
                //     const SizedBox(width: 12),
                //     SizedBox(
                //       width: 250,
                //       child: tagLesson(
                //         'Khoá học số 1',
                //         onTap: () {
                //           print("2");
                //         },
                //       ),
                //     ),
                //     const SizedBox(width: 12),
                //     SizedBox(
                //       width: 250,
                //       child: tagLesson(
                //         'Khoá học số 3',
                //         onTap: () {
                //           print('3');
                //         },
                //       ),
                //     ),
                //   ],
                // ),
              
              
              
              ),
              Flexible(
                // flex: 1,
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Thống kê tuần này",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 40),
                      StreamBuilder<List<ExamHistory>>(
                        stream: _examCtrl.getAllExamHistoryStream(),
                        builder: (context, snapshot) {
                          // Nếu chưa có dữ liệu hoặc đang tải
                          final historyList = snapshot.data ?? [];

                          // Lọc theo tuần
                          final now = DateTime.now();
                          // Tìm ngày đầu tuần (Thứ 2). Lưu ý: weekday trong Dart là 1 (Thứ 2) đến 7 (Chủ nhật)
                          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
                          final beginningOfToday = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

                          // Lọc danh sách chỉ lấy các bài làm từ đầu tuần tới giờ
                          final weeklyHistory = historyList.where((item) {
                            return item.submissionTime.isAfter(beginningOfToday);
                          }).toList();

                          // Tổng số bài đã làm (số lượng bản ghi history)
                          int totalExams = historyList.length;

                          // Tổng số câu hỏi đã làm (sum của totalQuestions)
                          int totalQuestions = historyList.fold(0, (sum, item) => sum + item.correctCount);

                          // Tổng thời gian làm bài (đổi từ giây sang phút)
                          int totalMinutes = historyList.fold(0, (sum, item) => sum + item.timeTakenSeconds) ~/ 60;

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
                                value: totalQuestions.toString(),
                              ),
                              boxView(
                                AppColor.buttomThirdCol,
                                AppVector.iconOclock,
                                "Thời gian\nPhút làm",
                                value: totalMinutes.toString(),
                                size: 30,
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

  Widget boxView(Color? color, String icon, String text, {double? size, String value = "0"}) {
    return Container(
      width: 105, // Tăng nhẹ độ rộng để tránh tràn chữ
      height: 155,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 8.0),
        child: Column(
          children: [
            SvgPicture.asset(icon, width: size ?? 24, height: size ?? 24),
            const SizedBox(height: 10),
            Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 5),
            Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12)
            ),
          ],
        ),
      ),
    );
  }

  Widget tagLesson(String courses, {VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque, // tăng vùng chạm
      onTap: onTap,
      child: Column(
        children: [
          Flexible(
            flex: 1,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
          ),
          Flexible(
            flex: 2,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          courses,
                          style: TextStyle(
                            color: AppColor.buttomThirdCol,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () {},
                          icon: SvgPicture.asset(AppVector.iconTag),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
