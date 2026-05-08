class Lesson {
  final String id;
  final String name;
  final String topicId;
  final String courseId;
  final int order;
  final String content;
  final String? videoUrl;
  final String? imageUrl;
  final String? introduction;
  final String? description;

  Lesson({
    required this.id,
    required this.name,
    required this.topicId,
    required this.courseId,
    this.order = 0,
    this.content = '',
    this.videoUrl,
    this.imageUrl,
    this.introduction,
    this.description,
  });

  factory Lesson.fromFirestore(dynamic doc, {String? topicId, String? courseId}) {
    final data = doc.data() as Map<String, dynamic>;
    return Lesson(
      id: doc.id,
      name: data['name'] ?? '',
      topicId: topicId ?? data['topicId'] ?? '',
      courseId: courseId ?? data['courseId'] ?? '',
      order: data['order'] ?? 0,
      content: data['content'] ?? '',
      videoUrl: data['videoUrl'],
      imageUrl: data['imageUrl'],
      introduction: data['introduction'],
      description: data['description'],
    );
  }
}
