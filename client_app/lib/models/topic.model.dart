class Topic {
  final String id;
  final String name;
  final String description;

  Topic({
    required this.id,
    required this.name,
    required this.description,
  });

  factory Topic.fromFirestore(Map<String, dynamic> data) {
    return Topic(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
    );
  }
}