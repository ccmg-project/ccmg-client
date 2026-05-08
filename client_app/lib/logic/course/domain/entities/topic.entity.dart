class Topic {
  final String id;
  final String name;
  final String description;
  final String courseId;
  final int order;
  final Map<String, dynamic> data;

  Topic({
    required this.id,
    required this.name,
    this.description = '',
    required this.courseId,
    this.order = 0,
    this.data = const {},
  });

  factory Topic.fromFirestore(dynamic doc, {String? courseId}) {
    final data = doc.data() as Map<String, dynamic>;
    return Topic(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      courseId: courseId ?? data['courseId'] ?? '',
      order: data['order'] ?? 0,
      data: data,
    );
  }
}
