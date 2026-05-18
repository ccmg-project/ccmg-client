class Course {
  final String id;
  final String name;
  final String thumbnail;
  final String source;
  final String category;
  final String learningMode;
  final String level;
  final String language;
  final String price;
  final DateTime? createdAt;

  Course({
    required this.id,
    required this.name,
    this.thumbnail = '',
    this.source = '',
    this.category = '',
    this.learningMode = 'Online',
    this.level = 'Cơ bản',
    this.language = 'Vietnamese',
    this.price = 'FREE',
    this.createdAt,
  });

  /// Cung cấp alias getter cho 'title' để tương thích với UI dùng 'title'
  String get title => name;
}
