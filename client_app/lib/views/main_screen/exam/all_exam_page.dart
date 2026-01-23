import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/models/exam.model.dart';
import 'package:client_app/models/exam_history.model.dart'; // Đảm bảo import model history
import 'package:client_app/views/main_screen/exam/detail_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllExamPage extends StatefulWidget {
  final String courseId;
  final String courseName;

  const AllExamPage({super.key, required this.courseId, required this.courseName});

  @override
  State<AllExamPage> createState() => _AllExamPageState();
}

class _AllExamPageState extends State<AllExamPage> {
  final ExamController _examCtrl = ExamController();
  List<Exam> _examList = [];
  bool _isLoadingExams = true;

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  Future<void> _loadExams() async {
    try {
      final exams = await _examCtrl.getExamsByCourse(widget.courseId);
      if (mounted) {
        setState(() {
          _examList = exams;
          _isLoadingExams = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingExams = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sử dụng StreamBuilder để lắng nghe toàn bộ lịch sử thi của user
    return StreamBuilder<List<ExamHistory>>(
      stream: _examCtrl.getAllExamHistoryStream(),
      builder: (context, snapshot) {
        // Lấy danh sách ID các đề đã làm (dùng Set để tìm kiếm nhanh hơn)
        final finishedExamIds = snapshot.data?.map((h) => h.examId).toSet() ?? {};

        return Scaffold(
          backgroundColor: AppColor.appBackground,
          appBar: AppBar(
            backgroundColor: AppColor.priAppbar,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColor.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Bộ đề: ${widget.courseName}',
              style: TextStyle(
                color: AppColor.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ),
          body: Column(
            children: [
              _buildSummaryHeader(finishedExamIds.length),
              Expanded(
                child: _isLoadingExams
                    ? const Center(child: CircularProgressIndicator())
                    : _examList.isEmpty
                    ? const Center(child: Text('Chưa có bộ đề nào.'))
                    : ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  itemCount: _examList.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final exam = _examList[index];
                    // Kiểm tra thật: Nếu examId nằm trong history thì là true
                    bool isFinished = finishedExamIds.contains(exam.id);
                    return _buildExamItem(exam, index + 1, isFinished);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryHeader(int finishedCount) {
    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFFA6C0D2), // Giữ màu xám xanh theo ảnh
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          _buildSummaryColumn("Tổng số đề", "${_examList.length}"),
          Container(width: 1, height: 40, color: Colors.black12),
          _buildSummaryColumn("Đã hoàn thành", "$finishedCount"),
        ],
      ),
    );
  }

  Widget _buildSummaryColumn(String title, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
          SizedBox(height: 5.h),
          Text(value, style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildExamItem(Exam exam, int index, bool isFinished) {

    // Lấy số lượng câu hỏi từ Map questions
    final int totalQuestions = exam.questions.length;
    // Lấy thời gian từ model
    final String duration = _formatTime(exam.durationMinutes);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailExamPage(
            examId: exam.id,
            examName: exam.name,
            courseId: widget.courseId,
          ),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Row(
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: AppColor.appBackground,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColor.textDisabled, // Dùng màu xám như yêu cầu
                  ),
                ),
              ),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.name,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColor.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "$totalQuestions câu hỏi • $duration phút",
                    style: TextStyle(fontSize: 12.sp, color: AppColor.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: isFinished ? AppColor.statusCompleted : AppColor.statusNotStarted,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                isFinished ? "Đã làm" : "Chưa làm",
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: isFinished ? AppColor.textCompleted : AppColor.textNotStarted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}