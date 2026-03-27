import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'detail_exam_page.dart';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ExamController _examCtrl = ExamController();
  final CourseController _courseCtrl = CourseController();

  List<Exam> _examList = [];
  List<String> _courseIds = [];
  bool _loading = true;
  String _search = '';
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCourses();
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _currentTab = _tabController.index);
      if (_courseIds.isNotEmpty) _loadData(_courseIds[_currentTab]);
    });
  }

  Future<void> _loadCourses() async {
    final courses = await _courseCtrl.getCoursesWithExams();
    if (!mounted) return;
    setState(() => _courseIds = courses.map((e) => e.id).toList());
    if (_courseIds.isNotEmpty) _loadData(_courseIds[0]);
  }

  Future<void> _loadData(String courseId) async {
    setState(() => _loading = true);
    final exams = await _examCtrl.getExamsByCourse(courseId);
    if (!mounted) return;
    setState(() {
      _examList = exams;
      _loading = false;
    });
  }

  // --- HÀM FIX: GIỐNG 100% ẢNH CHỤP MÀN HÌNH (DỒN HẾT VỀ TRÁI, KHÔNG KHOẢNG TRỐNG) ---
  void showQuestionsGrid(BuildContext context, Exam exam) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.75,
            maxChildSize: 0.95,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return Column(
                children: [
                  SizedBox(height: 12.h),
                  Container(
                    width: 45.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    "Danh sách câu hỏi",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: exam.questions.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: const Color(0xFFF1F5F9),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            // BẮT BUỘC LÀ START ĐỂ KHÔNG BỊ HỞ KHOẢNG TRỐNG
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // 1. Icon Bookmark (Màu xám nhạt như hình)
                              Icon(
                                Icons.bookmark_outline_rounded,
                                color: const Color(0xFFCBD5E1),
                                size: 24.sp,
                              ),
                              SizedBox(width: 12.w), // Khoảng cách từ icon đến chữ
                              
                              // 2. Chữ "Câu X" (Cố định độ rộng để các dòng thẳng hàng)
                              SizedBox(
                                width: 55.w, 
                                child: Text(
                                  "Câu ${index + 1}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15.sp,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                              ),

                              // 3. KHOẢNG CÁCH NHỎ CỐ ĐỊNH GIỮA CHỮ "CÂU" VÀ NÚT "A"
                              SizedBox(width: 8.w),

                              // 4. Cụm nút A B C D màu xám xanh
                              ...List.generate(4, (i) {
                                final label = String.fromCharCode(65 + i);
                                return Container(
                                  margin: EdgeInsets.only(right: 12.w), // Khoảng cách giữa A và B
                                  width: 38.w,
                                  height: 38.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFE2E8F0), // Nền xám xanh (Light Slate) giống hệt hình
                                  ),
                                  child: Center(
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF1E293B), // Chữ đậm màu đen
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ExamHistory>>(
      stream: _examCtrl.getAllExamHistoryStream(),
      builder: (context, snapshot) {
        final history = snapshot.data ?? [];
        final filtered = _examList.where((e) => e.name.toLowerCase().contains(_search.toLowerCase())).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8FAFC),
            elevation: 0,
            automaticallyImplyLeading: false,
            centerTitle: true,
            title: Text(
              "Bộ đề tổng hợp",
              style: TextStyle(color: const Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 20.sp),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColor.buttonprimaryCol,
              indicatorWeight: 4,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: AppColor.buttonprimaryCol,
              unselectedLabelColor: const Color(0xFF94A3B8),
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.sp),
              tabs: const [Tab(text: "Cơ sở"), Tab(text: "Chuyên môn")],
            ),
          ),
          body: Column(
            children: [
              // Thống kê
              Container(
                margin: EdgeInsets.all(20.w),
                padding: EdgeInsets.symmetric(vertical: 24.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColor.buttonprimaryCol, AppColor.buttonprimaryCol.withOpacity(0.85)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Row(
                  children: [
                    Expanded(child: Column(children: [Text("Tổng số đề", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13.sp)), SizedBox(height: 6.h), Text(_examList.length.toString(), style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w800, color: Colors.white))])),
                    Container(width: 1, height: 40, color: Colors.white24),
                    Expanded(child: Column(children: [Text("Đã hoàn thành", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13.sp)), SizedBox(height: 6.h), Text(history.length.toString(), style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w800, color: Colors.white))])),
                  ],
                ),
              ),
              // Search
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: "Tìm kiếm đề thi của bạn...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true, fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: AppColor.buttonprimaryCol)),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final e = filtered[i];
                          return Container(
                            margin: EdgeInsets.only(bottom: 16.h),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(16.w),
                              leading: Container(
                                width: 54.w, height: 54.w,
                                decoration: BoxDecoration(color: AppColor.buttonprimaryCol.withOpacity(0.08), borderRadius: BorderRadius.circular(16.r)),
                                child: Center(child: Text((i + 1).toString().padLeft(2, '0'), style: TextStyle(fontWeight: FontWeight.w800, color: AppColor.buttonprimaryCol))),
                              ),
                              title: Text(e.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16.sp)),
                              subtitle: Text("${e.questions.length} câu hỏi • 120 phút"),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailExamPage(examId: e.id, examName: e.name, courseId: _courseIds[_currentTab]))),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}