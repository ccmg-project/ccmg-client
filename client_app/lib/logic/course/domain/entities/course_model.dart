import 'package:flutter/material.dart';

class CourseModel {
  final String title;
  final String thumbnail;
  final String source;
  final String category;
  final String learningMode;
  final String level;
  final String language;
  final String price;

  CourseModel({
    required this.title,
    required this.thumbnail,
    required this.source,
    required this.category,
    required this.learningMode,
    required this.level,
    required this.language,
    required this.price,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      title: json['title'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      source: json['source'] ?? '',
      category: json['category'] ?? '',
      learningMode: json['learningMode'] ?? 'Online',
      level: json['level'] ?? 'Cơ bản',
      language: json['language'] ?? 'Vietnamese',
      price: json['price'] ?? 'FREE',
    );
  }
}

// Dữ liệu mẫu (Mock data) như yêu cầu
final List<CourseModel> mockCourses = [
  CourseModel(
    title: "Chuyên đề 1: Các quy định pháp luật về kinh doanh bất động sản",
    thumbnail: "https://images.unsplash.com/photo-1560518846-1ea118f396af?auto=format&fit=crop&q=80",
    source: "AutomationLand",
    category: "Chuyên đề đào tạo",
    learningMode: "Online",
    level: "Cơ bản",
    language: "Vietnamese",
    price: "FREE",
  ),
  CourseModel(
    title: "Chuyên đề 2: Kỹ năng định giá bất động sản",
    thumbnail: "https://images.unsplash.com/photo-1582407947304-fd86f028f716?auto=format&fit=crop&q=80",
    source: "AutomationLand",
    category: "Chuyên đề đào tạo",
    learningMode: "Online",
    level: "Nâng cao",
    language: "Vietnamese",
    price: "500.000 VNĐ",
  ),
];
