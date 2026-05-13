import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/exam/domain/entities/exam.entity.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:client_app/logic/course/providers/course_provider.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import '../../../organisms/exam/exam_list_item.dart';
import '../../../organisms/exam/exam_statistic_section.dart';
import 'package:client_app/core/localization/app_translation.dart';

class ExamPage extends ConsumerStatefulWidget {
  const ExamPage({super.key});

  @override
  ConsumerState<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends ConsumerState<ExamPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _currentTab = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentCategory = _currentTab == 0 ? 'CO_SO' : 'CHUYEN_MON';
    final examsAsync = ref.watch(examsByCategoryProvider(currentCategory));
    final historyAsync = ref.watch(myExamHistoryProvider);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColor.priAppbar,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          "exam_title".tr(ref),
          style: AppTypography.heading3.copyWith(
            color: AppColor.examPrimaryNavy,
            fontSize: 20.sp,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColor.buttonprimaryCol,
          indicatorWeight: 4,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: AppColor.buttonprimaryCol,
          unselectedLabelColor: AppColor.gray400,
          labelStyle: AppTypography.heading4.copyWith(fontSize: 15.sp),
          tabs: [
            Tab(text: "basic".tr(ref)),
            Tab(text: "professional".tr(ref)),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thống kê
          examsAsync.when(
            data: (exams) {
              final history = historyAsync.value ?? [];
              final filteredExams = exams
                  .where((e) =>
                      e.name.toLowerCase().contains(_search.toLowerCase()))
                  .toList();
              final int completedExamsCount = filteredExams
                  .where((exam) => history.any((h) => h.examId == exam.id))
                  .length;
              return ExamStatisticSection(
                totalExams: filteredExams.length,
                completedExams: completedExamsCount,
              );
            },
            loading: () => const ExamStatisticSection(totalExams: 0, completedExams: 0),
            error: (_, __) => const ExamStatisticSection(totalExams: 0, completedExams: 0),
          ),

          // Search
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: "search_exam_hint".tr(ref),
                hintStyle: AppTypography.bodyMd.copyWith(color: AppColor.gray400, fontSize: 15.sp),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColor.gray200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColor.buttonprimaryCol),
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w, top: 24.h, bottom: 12.h),
            child: Text(
              "all_exams".tr(ref),
              style: AppTypography.heading4.copyWith(
                fontSize: 16.sp,
                color: AppColor.examPrimaryNavy,
              ),
            ),
          ),

          SizedBox(height: 20.h),

          Expanded(
            child: examsAsync.when(
              data: (exams) {
                final history = historyAsync.value ?? [];
                final filtered = exams
                    .where((e) => e.name.toLowerCase().contains(_search.toLowerCase()))
                    .toList();

                if (filtered.isEmpty) {
                  return Center(child: Text("no_exams_found".tr(ref)));
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final e = filtered[i];
                    final bool isCompleted = history.any((h) => h.examId == e.id);
                    return ExamListItem(
                      title: e.name,
                      index: i,
                      questionCount: e.questions.length,
                      durationMinutes: e.durationSeconds ~/ 60,
                      isCompleted: isCompleted,
                      tag: _currentTab == 0 ? "CƠ SỞ" : "CHUYÊN MÔN",
                      onTap: () => AppNavigator.pushNamed(
                        context,
                        RouteName.detailExam,
                        arguments: {
                          'examId': e.id,
                          'examName': e.name,
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Lỗi: $err")),
            ),
          ),
        ],
      ),
    );
  }
}
