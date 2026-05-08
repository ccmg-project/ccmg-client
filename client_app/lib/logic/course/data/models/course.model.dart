import '../../domain/entities/course.entity.dart';

class CourseModel extends Course {
  CourseModel({
    required super.id,
    required super.name,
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
      name: (json['courseName'] ?? json['name'] ?? '').toString(),
      createdAt: created,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
