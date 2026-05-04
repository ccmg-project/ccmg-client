class WrongQuestionEntity {
  final String id;
  final String content;
  final List<String> options;
  final int correctOptionIndex; // Vị trí đáp án đúng (0, 1, 2, 3...)
  final int chosenOptionIndex;  // Vị trí đáp án sai mà user đã chọn
  final String? explanation;

  WrongQuestionEntity({
    required this.id,
    required this.content,
    required this.options,
    required this.correctOptionIndex,
    required this.chosenOptionIndex,
    this.explanation,
  });
}
