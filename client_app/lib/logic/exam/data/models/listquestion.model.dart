import '../../domain/entities/listquestion.entity.dart';

class ListQuestionModel extends ListQuestion {
  ListQuestionModel({
    required super.id,
    required super.content,
    required super.answers,
    required super.correctIndex,
    super.youtubeUrl,
    super.explanation,
    super.category,
    super.isBookmarked = false,
    super.audioPresignedUrl,
    super.optionAudioUrls,
  });

  factory ListQuestionModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedAnswers = [];
    List<String?>? parsedOptionAudioUrls;
    if (json['options'] is List) {
      final List<dynamic> options = json['options'];
      parsedAnswers = options.map((e) => e['text'].toString()).toList();
      parsedOptionAudioUrls = options.map((e) => e['audioPresignedUrl']?.toString()).toList();
    } else if (json['answers'] is Map) {
      final Map<String, dynamic> mapAnswers = Map<String, dynamic>.from(json['answers']);
      parsedAnswers = [
        mapAnswers['A']?.toString() ?? '',
        mapAnswers['B']?.toString() ?? '',
        mapAnswers['C']?.toString() ?? '',
        mapAnswers['D']?.toString() ?? '',
      ].where((e) => e.isNotEmpty).toList();
    } else if (json['answers'] is List) {
      parsedAnswers = List<String>.from(json['answers'].map((e) => e.toString()));
    }

    int index = 0;
    var rawIndex = json['correctIndex'];
    
    // Check if correctIndex is null but we have options with isCorrect
    if (rawIndex == null && json['options'] is List) {
      final List<dynamic> options = json['options'];
      index = options.indexWhere((e) => e['isCorrect'] == true);
      if (index == -1) index = 0;
    } else if (rawIndex is String) {
      index = int.tryParse(rawIndex) ?? 0;
    } else if (rawIndex is num) {
      index = rawIndex.toInt();
    }

    return ListQuestionModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      content: (json['content'] ?? '').toString(),
      answers: parsedAnswers,
      correctIndex: index,
      youtubeUrl: json['youtubeUrl']?.toString(),
      explanation: json['explanation']?.toString(),
      category: json['category']?.toString(),
      isBookmarked: json['isBookmarked'] == true || json['bookmarked'] == true,
      audioPresignedUrl: json['audioPresignedUrl']?.toString(),
      optionAudioUrls: parsedOptionAudioUrls,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'answers': answers,
      'correctIndex': correctIndex,
      'youtubeUrl': youtubeUrl,
      'explanation': explanation,
      'category': category,
      'isBookmarked': isBookmarked,
      'audioPresignedUrl': audioPresignedUrl,
      'optionAudioUrls': optionAudioUrls,
    };
  }
}
