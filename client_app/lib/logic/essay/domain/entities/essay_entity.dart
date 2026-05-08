class EssayCategory {
  static const String basic = "CO_SO";
  static const String professional = "CHUYEN_MON";
}

class EssayPrompt {
  final String id;
  final String content;
  final List<String> keywords;
  final String category;
  final bool isVerified;

  EssayPrompt({
    required this.id,
    required this.content,
    required this.keywords,
    required this.category,
    this.isVerified = false,
  });
}
