import 'package:client_app/logic/exam/domain/entities/exam.entity.dart';
import 'package:client_app/presentation/pages/main_screen/exam/review_exam_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:intl/intl.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/core/tokens/app_color.dart';

class TotalHistoryPage extends ConsumerStatefulWidget {
  final VoidCallback? onBackToHome;

  const TotalHistoryPage({super.key, this.onBackToHome});

  @override
  ConsumerState<TotalHistoryPage> createState() => _TotalHistoryPageState();
}

class _TotalHistoryPageState extends ConsumerState<TotalHistoryPage> {
  String _searchQuery = '';
  String _selectedTab = 'Tất cả'; // "Tất cả", "Đạt", "Chưa đạt"
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(myExamHistoryProvider);
    final examsAsync = ref.watch(allExamsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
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
      ),
      body: examsAsync.when(
        data: (examList) {
          final Map<String, Exam> examsMap = {for (var e in examList) e.id: e};
          
          return historyAsync.when(
            data: (allHistory) {
              if (allHistory.isEmpty) return _buildEmptyState();
              
              final sortedHistory = [...allHistory];
              sortedHistory.sort((a, b) => b.submissionTime.compareTo(a.submissionTime));

              // Filter by Query & Tab
              final filteredList = sortedHistory.where((history) {
                final exam = examsMap[history.examId];
                final examName = exam?.name.toLowerCase() ?? '';
                final bool matchQuery = _searchQuery.isEmpty || examName.contains(_searchQuery.toLowerCase());
                
                final bool isPassed = history.score >= 50; 
                bool matchTab = true;
                if (_selectedTab == 'Đạt') matchTab = isPassed;
                if (_selectedTab == 'Chưa đạt') matchTab = !isPassed;

                return matchQuery && matchTab;
              }).toList();

              return Column(
                children: [
                  _buildSearchBar(),
                  _buildTabs(),
                  Expanded(
                    child: filteredList.isEmpty 
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              return _buildHistoryCard(context, filteredList[index], examsMap);
                            },
                          ),
                  )
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text("Lỗi lịch sử: $err")),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Lỗi đề thi: $err")),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        decoration: InputDecoration(
          hintText: "Tìm kiếm đề thi...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14.sp),
          border: InputBorder.none,
          icon: Icon(Icons.search, color: Colors.grey.shade400, size: 20.sp),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: ['Tất cả', 'Đạt', 'Chưa đạt'].map((tab) {
          bool isSelected = _selectedTab == tab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = tab),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected ? AppColor.buttonprimaryCol : Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? AppColor.buttonprimaryCol : Colors.grey.shade200,
                ),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13.sp,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, ExamHistory history, Map<String, Exam> examsMap) {
    final bool isPassed = history.score >= 50;
    final Color scoreColor = isPassed ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
    
    final exam = examsMap[history.examId];
    final String displayExamName = exam?.name ?? "Đề thi không rõ";

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReviewExamPage(
                examId: history.examId,
                examResult: history,
                examName: displayExamName,
              ),
            ),
          );
        },
        title: Text(
          displayExamName,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.sp),
        ),
        subtitle: Text(DateFormat('HH:mm dd/MM/yyyy').format(history.submissionTime)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${history.score}%",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                color: scoreColor,
              ),
            ),
            Text(
              "${history.correctCount}/${history.totalQuestions} câu",
              style: TextStyle(fontSize: 11.sp, color: Colors.grey),
            ),
          ],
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
          const Text("Không tìm thấy bài làm nào!", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
