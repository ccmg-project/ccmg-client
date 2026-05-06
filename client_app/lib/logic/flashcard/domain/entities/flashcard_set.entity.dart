class FlashcardSet {
  final String id;
  final String title;
  final String subtitle;
  final String difficulty;
  final String description;
  final int cardCount;

  FlashcardSet({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.difficulty = 'Cơ bản',
    this.description = '',
    this.cardCount = 0,
  });

  factory FlashcardSet.fromMap(String id, Map<String, dynamic> map) {
    return FlashcardSet(
      id: id,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      difficulty: map['difficulty'] ?? 'Cơ bản',
      description: map['description'] ?? '',
      cardCount: map['cardCount'] ?? 0,
    );
  }
}
