import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/course.model.dart';

class CourseLocalDataSource {
  Future<List<CourseModel>> getCoursesFromAssets() async {
    try {
      final String response = await rootBundle.loadString('assets/data/data.json');
      final data = await json.decode(response);
      final List<dynamic> coursesJson = data['courses'] ?? [];
      
      // Map JSON data to list CourseModel
      return coursesJson.map((json) => CourseModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Lỗi đọc dữ liệu khóa học local: $e');
    }
  }
}
