// Lesson.dart - Model cho Bài học
import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  final String id;
  final String name; // Tên bài học
  final String content;
  final String? introduction; // Giới thiệu về bài học
  final String? description; // Mô tả chi tiết về bài học
  final String? videoUrl; // URL video nếu có
  final String? imageUrl; // URL hình ảnh nếu có
  final int order; // Thứ tự bài học trong chương
  final DateTime? createdAt;
  final String? topicId; // ID của chương chứa bài học này
  final String? courseId; // ID của khóa học (để dễ truy vấn)

  Lesson({
    required this.id,
    required this.name,
    required this.content,
    this.introduction,
    this.description,
    this.videoUrl,
    this.imageUrl,
    this.order = 0,
    this.createdAt,
    this.topicId,
    this.courseId,
  });

  factory Lesson.newLesson(String name, String content, {int order = 0}) {
    return Lesson(
      id: '',
      name: name,
      content: content,
      order: order,
      createdAt: DateTime.now(),
    );
  }

  factory Lesson.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String? topicId,
    String? courseId,
  }) {
    final data = doc.data() ?? {};

    DateTime? created;

    // Hỗ trợ cả 'lessonName' và 'name' cho tên bài học
    final lessonName = data['lessonName'] ?? data['name'] ?? '';

    // Hỗ trợ content có thể là null hoặc rỗng
    final lessonContent = (data['content'] ?? '').toString();

    // Lấy introduction và description
    final introduction = data['introduction']?.toString();
    final description = data['description']?.toString();

    final order = (data['order'] as num? ?? 0).toInt();

    final lesson = Lesson(
      id: doc.id,
      name: lessonName.toString(),
      content: lessonContent,
      introduction: introduction,
      description: description,
      videoUrl: data['videoUrl']?.toString(),
      imageUrl: data['imageUrl']?.toString(),
      order: order,
      createdAt: created,
      topicId: topicId,
      courseId: courseId,
    );

    return lesson;
  }

  Map<String, dynamic> toJson({bool includeCreatedAt = true}) {
    return {
      'lessonName': name,
      'content': content,
      'order': order,
      if (introduction != null) 'introduction': introduction,
      if (description != null) 'description': description,
      if (videoUrl != null) 'videoUrl': videoUrl,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (includeCreatedAt && createdAt != null)
        'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  Lesson copyWith({
    String? id,
    String? name,
    String? content,
    String? introduction,
    String? description,
    String? videoUrl,
    String? imageUrl,
    int? order,
    DateTime? createdAt,
    String? topicId,
    String? courseId,
  }) {
    return Lesson(
      id: id ?? this.id,
      name: name ?? this.name,
      content: content ?? this.content,
      introduction: introduction ?? this.introduction,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      topicId: topicId ?? this.topicId,
      courseId: courseId ?? this.courseId,
    );
  }
}
