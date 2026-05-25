import '../../domain/entities/course.entity.dart';

class CourseModel extends Course {
  CourseModel({
    required super.id,
    required super.name,
    required super.thumbnail,
    super.source,
    super.category,
    super.learningMode,
    super.level,
    super.language,
    super.price,
    super.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final ts = json['createdAt'];
    DateTime? created;
    if (ts is String) {
      created = DateTime.tryParse(ts);
    } else if (ts is DateTime) {
      created = ts;
    }

    return CourseModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: (json['title'] ?? json['courseName'] ?? json['name'] ?? '').toString(),
      thumbnail: json['thumbnail']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      learningMode: json['learningMode']?.toString() ?? 'Online',
      level: json['level']?.toString() ?? 'Cơ bản',
      language: json['language']?.toString() ?? 'Vietnamese',
      price: json['price']?.toString() ?? 'FREE',
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'thumbnail': thumbnail,
      'source': source,
      'category': category,
      'learningMode': learningMode,
      'level': level,
      'language': language,
      'price': price,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
