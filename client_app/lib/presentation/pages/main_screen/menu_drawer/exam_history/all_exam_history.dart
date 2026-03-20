import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/models/exam_history.model.dart';
import 'package:intl/intl.dart';

class TotalHistoryPage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const TotalHistoryPage({super.key, this.onBackToHome});

  @override
  State<TotalHistoryPage> createState() => _TotalHistoryPageState();
}

class _TotalHistoryPageState extends State<TotalHistoryPage> {
  final ExamController _examController = ExamController();
  int _limit = 10;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: AppColor.appBackground,
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              onPressed: () {
                if (widget.onBackToHome != null) {
                  widget.onBackToHome!();
                } else {
                  Navigator.pop(context);
                }
              },
              icon: Image.asset(AppIcons.imgBack, color: Colors.black),
            ),
            Text(
              "Lịch sử kiểm tra",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 18.sp,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<ExamHistory>>(
        stream: _examController.getAllExamHistoryStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allHistory = snapshot.data!;

          if (allHistory.isEmpty) return _buildEmptyState();

          // ✅ FIX: không mutate list gốc
          final sorted = [...allHistory]
            ..sort((a, b) => b.submissionTime.compareTo(a.submissionTime));

          final displayList = sorted.take(_limit).toList();

          return CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyStatsDelegate(
                  allHistory: sorted,
                  minHeight: 80.h,
                  maxHeight: 160.h,
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.all(20.w),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildHistoryCard(displayList[index], index + 1),
                    childCount: displayList.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(ExamHistory history, int attemptNumber) {
    final isPassed = history.score >= 50;

    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: ListTile(
        leading: Icon(
          isPassed ? Icons.check_circle : Icons.cancel,
          color: isPassed ? Colors.green : Colors.red,
        ),
        title: Text("Lần làm bài #$attemptNumber"),
        subtitle: Text(
          DateFormat('dd/MM/yyyy HH:mm').format(history.submissionTime),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${history.correctCount}/${history.totalQuestions}"),
            Text("${history.score}%"),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        "Chưa có lịch sử",
        style: TextStyle(fontSize: 16.sp, color: Colors.grey),
      ),
    );
  }
}

// ================= STICKY HEADER =================

class _StickyStatsDelegate extends SliverPersistentHeaderDelegate {
  final List<ExamHistory> allHistory;
  final double minHeight;
  final double maxHeight;

  _StickyStatsDelegate({
    required this.allHistory,
    required this.minHeight,
    required this.maxHeight,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final percent = shrinkOffset / (maxHeight - minHeight);

    final total = allHistory.length;

    double avgScore = 0;
    int passCount = 0;

    // ✅ FIX crash
    if (total > 0) {
      avgScore =
          allHistory.map((e) => e.score).fold(0, (a, b) => a + b) / total;

      passCount = allHistory.where((e) => e.score >= 50).length;
    }

    return Container(
      color: AppColor.appBackground,
      padding: EdgeInsets.all(16.w),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.buttonprimaryCol,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Center(
          child: Text(
            "$total bài | ${avgScore.toStringAsFixed(1)}% | ${(total == 0 ? 0 : (passCount / total * 100).round())}%",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}