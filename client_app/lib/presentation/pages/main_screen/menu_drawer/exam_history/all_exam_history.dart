import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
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
  int _limit = 10;

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showLimitPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                "Số lượng hiển thị",
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10.h),
              ...[10, 20, 50, 100].map((value) {
                final isSelected = _limit == value;
                return ListTile(
                  onTap: () {
                    setState(() => _limit = value);
                    Navigator.pop(context);
                  },
                  leading: Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected ? AppColor.buttonprimaryCol : Colors.grey,
                  ),
                  title: Text(
                    "Hiện $value bài gần nhất",
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColor.buttonprimaryCol
                          : AppColor.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColor.appBackground,
        surfaceTintColor: Colors.transparent, // Fix lỗi đậm màu
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              onPressed: () {
                if (widget.onBackToHome != null) {
                  widget.onBackToHome!();
                } else {
                  // Chỉ dùng pop() làm fallback nếu nó được push lên như một Route
                  Navigator.of(context).pop();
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
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return _buildEmptyState();

          final allHistory = snapshot.data!;
          allHistory.sort(
            (a, b) => b.submissionTime.compareTo(a.submissionTime),
          );
          final displayList = allHistory.take(_limit).toList();

          return CustomScrollView(
            slivers: [
              // CARD THỐNG KÊ BIẾN HÌNH (Sticky)
              SliverPersistentHeader(
                pinned: true, // Giúp nó dính lên đầu
                delegate: _StickyStatsDelegate(
                  allHistory: allHistory,
                  minHeight: 80.h, // Chiều cao khi thu nhỏ
                  maxHeight: 160.h, // Chiều cao khi mở rộng
                ),
              ),

              // Filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Danh sách gần đây",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _buildLimitDropdown(),
                    ],
                  ),
                ),
              ),

              // Danh sách bài làm
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildHistoryCard(
                      context,
                      displayList[index],
                      allHistory.length - index,
                    ),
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

  // Widget Thống kê nhanh
  Widget _buildQuickStats(List<ExamHistory> data) {
    int total = data.length;
    double avgScore = data.map((e) => e.score).reduce((a, b) => a + b) / total;

    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColor.buttonprimaryCol,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Tổng số bài", total.toString()),
          Container(width: 1, height: 40, color: Colors.white24),
          _statItem("Điểm TB", "${avgScore.toStringAsFixed(1)}%"),
          Container(width: 1, height: 40, color: Colors.white24),
          _statItem(
            "Tỉ lệ đạt",
            "${((data.where((e) => e.score >= 50).length / total) * 100).round()}%",
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
        ),
      ],
    );
  }

  // Widget Dropdown chọn giới hạn hiển thị
  Widget _buildLimitDropdown() {
    return InkWell(
      onTap: () => _showLimitPicker(context),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColor.surface, // Hoặc Colors.white
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColor.divider.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Hiện $_limit",
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.textPrimary,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.unfold_more_rounded,
              size: 16.sp,
              color: AppColor.primary,
            ),
          ],
        ),
      ),
    );
  }

  // Tận dụng chính xác UI Card của bạn
  Widget _buildHistoryCard(
    BuildContext context,
    ExamHistory history,
    int attemptNumber,
  ) {
    final bool isPassed = history.score >= 50;
    final Color statusBg = isPassed
        ? AppColor.statusCompleted
        : AppColor.statusNotStarted;
    final Color statusText = isPassed
        ? AppColor.textCompleted
        : AppColor.textNotStarted;

    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
        onTap: () {
          // Điều hướng đến trang xem lại bài (Review)
        },
        leading: Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(color: statusBg, shape: BoxShape.circle),
          child: Icon(
            isPassed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: statusText,
            size: 30.sp,
          ),
        ),
        title: Text(
          "Lần làm bài #$attemptNumber",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5.h),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 12.sp, color: Colors.grey),
                SizedBox(width: 5.w),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(history.submissionTime),
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${history.correctCount}/${history.totalQuestions}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: statusText,
                fontSize: 18.sp,
              ),
            ),
            Text(
              "Điểm: ${history.score}%",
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_edu, size: 80.sp, color: Colors.grey[300]),
          SizedBox(height: 15.h),
          Text(
            "Bạn chưa thực hiện bài thi nào!",
            style: TextStyle(fontSize: 16.sp, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// LỚP XỬ LÝ ANIMATION BIẾN HÌNH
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
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Tính toán tỉ lệ cuộn: 0.0 là đang ở đỉnh, 1.0 là đã thu nhỏ hoàn toàn
    final percent = shrinkOffset / (maxHeight - minHeight);

    // Tính toán các thông số
    int total = allHistory.length;
    double avgScore =
        allHistory.map((e) => e.score).reduce((a, b) => a + b) / total;

    return Container(
      color: AppColor.appBackground, // Nền trùng với body để không lộ
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.buttonprimaryCol,
          borderRadius: BorderRadius.circular(percent > 0.5 ? 15.r : 20.r),
          boxShadow: [
            BoxShadow(
              color: AppColor.buttonprimaryCol.withOpacity(0.3),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Nội dung khi MỞ RỘNG (Dùng Opacity để ẩn dần khi cuộn)
            Opacity(
              opacity: (1 - percent).clamp(0.0, 1.0),
              child: percent > 0.8
                  ? const SizedBox()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem("Tổng bài", total.toString()),
                        _statItem("Điểm TB", "${avgScore.toStringAsFixed(1)}%"),
                        _statItem(
                          "Tỉ lệ đạt",
                          "${((allHistory.where((e) => e.score >= 50).length / total) * 100).round()}%",
                        ),
                      ],
                    ),
            ),

            // Nội dung khi THU NHỎ (Hiện lên khi cuộn xuống)
            Opacity(
              opacity: percent.clamp(0.0, 1.0),
              child: percent < 0.2
                  ? const SizedBox()
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Hiệu suất tổng quát:",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                          Text(
                            "${avgScore.toStringAsFixed(1)}% | $total bài",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
        ),
      ],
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
