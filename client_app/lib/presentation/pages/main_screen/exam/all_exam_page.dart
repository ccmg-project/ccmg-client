import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/models/exam.model.dart';
import 'package:client_app/models/exam_history.model.dart';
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

        final finishedIds = allHistory.map((e) => e.examId).toSet();

        final filtered = _examList.where((exam) {
          final matchSearch = exam.name
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

          final isDone = finishedIds.contains(exam.id);

          if (_filterStatus == 'Đã làm') return matchSearch && isDone;
          if (_filterStatus == 'Chưa làm') return matchSearch && !isDone;

          return matchSearch;
        }).toList();

        return Scaffold(
          backgroundColor: AppColor.background,
          appBar: AppBar(
            backgroundColor: AppColor.background,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back,
                  color: AppColor.textpriCol),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Bộ đề: ${widget.courseName}',
              style: TextStyle(
                color: AppColor.textpriCol,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ),
          body: Column(
            children: [
              _summary(),

              /// SEARCH + FILTER
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 45.h,
                        decoration: BoxDecoration(
                          color: AppColor.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: TextField(
                          onChanged: (v) =>
                              setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: "Tìm kiếm...",
                            border: InputBorder.none,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    _filterDropdown(),
                  ],
                ),
              ),

              SizedBox(height: 15.h),

              Expanded(
                child: _isLoadingExams
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? const Center(child: Text("Không có dữ liệu"))
                        : ListView.builder(
                            padding: EdgeInsets.all(16.w),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) {
                              final exam = filtered[i];
                              final done =
                                  finishedIds.contains(exam.id);
                              return _item(exam, i + 1, done);
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterDropdown() {
    return DropdownButton<String>(
      value: _filterStatus,
      items: ['Tất cả', 'Đã làm', 'Chưa làm']
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => setState(() => _filterStatus = v!),
    );
  }

  Widget _summary() {
    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColor.buttonprimaryCol.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _col("Tổng", "${_examList.length}"),
        ],
      ),
    );
  }

  Widget _col(String title, String value) {
    return Column(
      children: [
        Text(title),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _item(Exam exam, int index, bool done) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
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
        leading: Text(index.toString()),
        title: Text(
          exam.name,
          style: const TextStyle(color: AppColor.textpriCol),
        ),
        subtitle: Text(
          "${exam.questions.length} câu",
          style: const TextStyle(color: AppColor.textSecondCol),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: done
                ? AppColor.buttonprimaryCol.withOpacity(0.1)
                : AppColor.border,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            done ? "Đã làm" : "Chưa làm",
            style: TextStyle(
              color: done
                  ? AppColor.buttonprimaryCol
                  : AppColor.textSecondCol,
            ),
          ),
        ),
      ),
    );
  }
}