class ListQuestion {
  final String id;
  final String content;
  final List<String> answers;
  final int correctIndex;
  final String? youtubeUrl;
  final String? explanation;
  final String? category;
  final bool isBookmarked;

  ListQuestion({
    required this.id,
    required this.content,
    required this.answers,
    required this.correctIndex,
    this.youtubeUrl,
    this.explanation,
    this.category,
    this.isBookmarked = false,
  });
}
