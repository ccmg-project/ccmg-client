import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart'; // Đảm bảo import model history
import 'package:client_app/presentation/pages/main_screen/exam/detail_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllExamPage extends StatefulWidget {
  final String courseId;
  final String courseName;

  const AllExamPage({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  State<AllExamPage> createState() => _AllExamPageState();
}

class _AllExamPageState extends State<AllExamPage> {
  final ExamController _examCtrl = ExamController();
  List<Exam> _examList = [];
  bool _isLoadingExams = true;
  String _searchQuery = '';
  String _filterStatus = 'Tất cả';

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
    return StreamBuilder<List<ExamHistory>>(
      stream: _examCtrl.getAllExamHistoryStream(),
      builder: (context, snapshot) {
        final allHistory = snapshot.data ?? [];
        final currentCourseExamIds = _examList.map((e) => e.id).toSet();
        final finishedExamIdsInThisCourse = allHistory
            .map((h) => h.examId)
            .where((id) => currentCourseExamIds.contains(id))
            .toSet();

        // Lọc theo danh sách
        List<Exam> filteredExams = _examList.where((exam) {
          // Lọc theo Search Query
          bool matchesSearch = exam.name.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

          // Lọc theo Status
          bool isFinished = finishedExamIdsInThisCourse.contains(exam.id);
          bool matchesStatus = true;
          if (_filterStatus == 'Đã làm') matchesStatus = isFinished;
          if (_filterStatus == 'Chưa làm') matchesStatus = !isFinished;

          return matchesSearch && matchesStatus;
        }).toList();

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
              _buildSummaryHeader(finishedExamIdsInThisCourse.length),

              // --- Search & Filter --- //
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  children: [
                    // Thanh Search
                    Expanded(
                      child: Container(
                        height: 45.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: TextField(
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: "Tìm kiếm bộ đề...",
                            hintStyle: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.grey,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              size: 20.sp,
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 10.h,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    // Dropdown Lọc
                    _buildFilterDropdown(),
                  ],
                ),
              ),
              SizedBox(height: 15.h),

              Expanded(
                child: _isLoadingExams
                    ? const Center(child: CircularProgressIndicator())
                    : filteredExams.isEmpty
                    ? const Center(child: Text('Không tìm thấy bộ đề phù hợp.'))
                    : ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 5.h,
                        ),
                        itemCount: filteredExams.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final exam = filteredExams[index];
                          bool isFinished = finishedExamIdsInThisCourse
                              .contains(exam.id);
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

  // Dropdown Lọc Trạng Thái
  Widget _buildFilterDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      height: 45.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _filterStatus,
          icon: Icon(Icons.filter_list, size: 20.sp, color: AppColor.primary),
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
          items: <String>['Tất cả', 'Đã làm', 'Chưa làm'].map((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _filterStatus = val);
          },
        ),
      ),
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
          Text(
            title,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 5.h),
          Text(
            value,
            style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    if (totalSeconds <= 0) return "00:00";

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final hoursStr = hours.toString().padLeft(2, '0');
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    // Nếu có giờ thì hiển thị cả 3 cụm, không thì chỉ hiển thị Phút:Giây
    if (hours > 0) {
      return '$hoursStr:$minutesStr:$secondsStr';
    } else {
      return '$minutesStr:$secondsStr';
    }
  }

  Widget _buildExamItem(Exam exam, int index, bool isFinished) {
    // Lấy số lượng câu hỏi từ Map questions
    final int totalQuestions = exam.questions.length;
    // Lấy thời gian từ model
    final String duration = _formatTime(exam.durationSeconds);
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
                    "$totalQuestions câu hỏi • $duration",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: isFinished
                    ? AppColor.statusCompleted
                    : AppColor.statusNotStarted,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                isFinished ? "Đã làm" : "Chưa làm",
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: isFinished
                      ? AppColor.textCompleted
                      : AppColor.textNotStarted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
