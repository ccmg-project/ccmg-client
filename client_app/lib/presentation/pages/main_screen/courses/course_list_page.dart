import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/core/tokens/app_color.dart';
import '../../../../logic/course/providers/course_provider.dart';
import '../../../../logic/course/data/models/course.model.dart';
import '../../../organisms/course/course_card_widget.dart';

class CourseListPage extends ConsumerWidget {
  const CourseListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final coursesAsync = ref.watch(automationLandCoursesProvider);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColor.priAppbar,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back, 
            color: theme.appBarTheme.iconTheme?.color ?? Colors.black
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          'Chuyên đề', 
          style: TextStyle(
            color: theme.appBarTheme.titleTextStyle?.color ?? AppColor.examPrimaryNavy, 
            fontWeight: FontWeight.bold, 
            fontSize: 20
          )
        ),
      ),
      body: coursesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            'Lỗi tải danh sách khóa học: $err',
            style: const TextStyle(color: Colors.red),
          ),
        ),
        data: (courses) {
          if (courses.isEmpty) {
            return const Center(child: Text('Không có khóa học nào được tìm thấy.'));
          }
          
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final course = courses[index];
              
              // Chuyển đổi sang Map raw data để tương thích ngược với CourseDetailPage cũ
              final rawCourseData = course is CourseModel 
                  ? course.toJson() 
                  : <String, dynamic>{};

              return CourseCardWidget(
                course: course,
                index: index,
                rawCourseData: rawCourseData,
              );
            },
          );
        },
      ),
    );
  }
}
