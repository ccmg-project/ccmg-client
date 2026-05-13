import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:client_app/core/tokens/app_color.dart';
import '../../../../logic/course/domain/entities/course_model.dart';
import '../../../organisms/course/course_card_widget.dart';

class CourseListPage extends StatefulWidget {
  const CourseListPage({Key? key}) : super(key: key);

  @override
  State<CourseListPage> createState() => _CourseListPageState();
}

class _CourseListPageState extends State<CourseListPage> {
  List<CourseModel> _courses = [];
  List<Map<String, dynamic>> _rawCourses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/data/data.json');
      final data = await json.decode(response);
      
      final List<dynamic> allCourses = data['courses'] ?? [];
      
      // Lọc các khóa học của AutomationLand và map sang CourseModel
      final filteredRaw = allCourses.where((c) => c['source'] == 'AutomationLand').toList();
      
      setState(() {
        _rawCourses = filteredRaw.cast<Map<String, dynamic>>();
        _courses = _rawCourses.map((e) => CourseModel.fromJson(e)).toList();
        
        // Nếu muốn test với Mock Data (bỏ comment dòng dưới)
        // _courses = mockCourses;
        
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Đồng bộ màu nền và màu AppBar theo theme chung của app
    final theme = Theme.of(context);
    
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _courses.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final course = _courses[index];
                final rawCourseData = _rawCourses.isNotEmpty ? _rawCourses[index] : <String, dynamic>{};
                
                // Gọi Widget Card đã tách
                return CourseCardWidget(
                  course: course,
                  index: index,
                  rawCourseData: rawCourseData,
                );
              },
            ),
    );
  }
}
