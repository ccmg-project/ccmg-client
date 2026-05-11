class CourseContentData {
  final int? courseIndex;
  final List<CourseSection> sections;

  CourseContentData({this.courseIndex, required this.sections});

  factory CourseContentData.fromJson(Map<String, dynamic> json) {
    return CourseContentData(
      courseIndex: json['courseIndex'],
      sections: json['sections'] != null
          ? (json['sections'] as List).map((i) => CourseSection.fromJson(i)).toList()
          : [],
    );
  }
}

class CourseSection {
  final dynamic id;
  final String label;
  final String title;
  final List<CourseSubsection> subsections;

  CourseSection({this.id, required this.label, required this.title, required this.subsections});

  factory CourseSection.fromJson(Map<String, dynamic> json) {
    return CourseSection(
      id: json['id'],
      label: json['label'] ?? '',
      title: json['title'] ?? '',
      subsections: json['subsections'] != null
          ? (json['subsections'] as List).map((i) => CourseSubsection.fromJson(i)).toList()
          : [],
    );
  }
}

class CourseSubsection {
  final dynamic id;
  final String title;
  final List<CourseContentItem> content;

  CourseSubsection({this.id, required this.title, required this.content});

  factory CourseSubsection.fromJson(Map<String, dynamic> json) {
    return CourseSubsection(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] != null
          ? (json['content'] as List).map((i) => CourseContentItem.fromJson(i)).toList()
          : [],
    );
  }
}

class CourseContentItem {
  final String type;
  final String? text;
  final List<String>? items;

  CourseContentItem({required this.type, this.text, this.items});

  factory CourseContentItem.fromJson(Map<String, dynamic> json) {
    return CourseContentItem(
      type: json['type'] ?? 'paragraph',
      text: json['text'],
      items: json['items'] != null ? List<String>.from(json['items']) : null,
    );
  }
}
