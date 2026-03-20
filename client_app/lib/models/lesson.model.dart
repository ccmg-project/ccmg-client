class Lesson {
  final String id;
  final String name;
  final String content;
  final String? videoUrl;
  final String? imageUrl;
  final int order;

  Lesson({
    required this.id,
    required this.name,
    required this.content,
    this.videoUrl,
    this.imageUrl,
    this.order = 0,
  });

  factory Lesson.fromFirestore(String id, Map<String, dynamic> data) {
    return Lesson(
      id: id,
      name: data['name'] ?? '',
      content: data['content'] ?? '',
      videoUrl: data['videoUrl'],
      imageUrl: data['imageUrl'],
      order: data['order'] ?? 0,
    );
  }
}