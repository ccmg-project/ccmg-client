import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:intl/intl.dart';

class TotalHistoryPage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const TotalHistoryPage({super.key, this.onBackToHome});

  @override
  State<TotalHistoryPage> createState() => _TotalHistoryPageState();
}

class _TotalHistoryPageState extends State<TotalHistoryPage> {
  final ExamController _examController = ExamController();
  
  Map<String, Exam> _examsMap = {};
  bool _isLoadingExams = true;
  String _searchQuery = '';
  String _selectedTab = 'Tất cả'; // "Tất cả", "Đạt", "Chưa đạt"
  
  late Stream<List<ExamHistory>> _historyStream;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _historyStream = _examController.getAllExamHistoryStream();
    _loadExamsMap();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExamsMap() async {
    final map = await _examController.getAllExamsMap();
    if (mounted) {
      setState(() {
        _examsMap = map;
        _isLoadingExams = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // AppColor.appBackground similar
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (widget.onBackToHome != null) {
              widget.onBackToHome!();
            } else {
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop();
              }
            }
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black54),
        ),
        title: Text(
          "Lịch sử làm bài",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 18.sp,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black54),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black54),
            onPressed: () {
              if (widget.onBackToHome != null) {
                widget.onBackToHome!();
              } else if (Navigator.canPop(context)) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: _isLoadingExams 
          ? const Center(child: CircularProgressIndicator()) 
          : StreamBuilder<List<ExamHistory>>(
        stream: _historyStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) return _buildEmptyState();

          final allHistory = snapshot.data!;
          allHistory.sort((a, b) => b.submissionTime.compareTo(a.submissionTime));

          // Filter by Query & Tab
          final filteredList = allHistory.where((history) {
            final examName = _examsMap[history.examId]?.name.toLowerCase() ?? '';
            final bool matchQuery = _searchQuery.isEmpty || examName.contains(_searchQuery.toLowerCase());
            
            final bool isPassed = history.score >= 50; // Assume 50% is passing
            bool matchTab = true;
            if (_selectedTab == 'Đạt') matchTab = isPassed;
            if (_selectedTab == 'Chưa đạt') matchTab = !isPassed;

            return matchQuery && matchTab;
          }).toList();

          return Column(
            children: [
              _buildTopStats(allHistory),
              _buildSearchBar(),
              _buildTabs(),
              _buildListHeader(filteredList.length),
              Expanded(
                child: filteredList.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          // Try to calculate attempt number
                          final targetHistory = filteredList[index];
                          // original array is sorted descending by submission time
                          // attempt number could be (total length for this exam - index of it) but user mock doesn't show attempt number, it shows name.
                          return _buildHistoryCard(context, targetHistory);
                        },
                      ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopStats(List<ExamHistory> data) {
    int total = data.length;
    double avgScore = total > 0 ? data.map((e) => e.score).reduce((a, b) => a + b) / total : 0;
    int passedCount = data.where((e) => e.score >= 50).length;
    int passRate = total > 0 ? ((passedCount / total) * 100).round() : 0;

    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1D51B8), // Blue color from design
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D51B8).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(total.toString(), "TỔNG BÀI"),
          Container(width: 1, height: 40.h, color: Colors.white24),
          _statItem("${avgScore.toStringAsFixed(1)}%", "ĐIỂM TB"),
          Container(width: 1, height: 40.h, color: Colors.white24),
          _statItem("$passRate%", "TỈ LỆ ĐẠT"),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        decoration: InputDecoration(
          hintText: "Tìm theo tên đề thi...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14.sp),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
          suffixIcon: _searchQuery.isNotEmpty 
            ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
              )
            : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFF1D51B8)),
          )
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Tất cả', 'Đạt', 'Chưa đạt'];
    return Container(
      margin: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r)
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = _selectedTab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = tab),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? const Color(0xFF5A81CE) : Colors.transparent,
                      width: 2.h,
                    )
                  )
                ),
                child: Center(
                  child: Text(
                    tab,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF5A81CE) : Colors.grey.shade500,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 14.sp
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListHeader(int count) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Chi tiết trắc nghiệm",
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87
            ),
          ),
          Text(
            "($count)",
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, ExamHistory history) {
    final bool isPassed = history.score >= 50;
    final Color scoreColor = isPassed ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
    
    final exam = _examsMap[history.examId];
    final String displayExamName = exam?.name ?? "Đề thi không rõ";
    final String courseId = exam?.courseId ?? "";

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade100)
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {
            if (courseId.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReviewExamPage(
                    courseId: courseId,
                    examId: history.examId,
                    userAnswers: history.userAnswers,
                    examName: displayExamName,
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayExamName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                          color: Colors.black87
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        DateFormat('HH:mm dd/MM/yyyy').format(history.submissionTime),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade500
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${history.score}%",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: scoreColor
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "${history.correctCount}/${history.totalQuestions} câu",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade500
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history_edu, size: 80.sp, color: Colors.grey[300]),
          SizedBox(height: 15.h),
          Text(
            "Không tìm thấy bài làm nào!",
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

