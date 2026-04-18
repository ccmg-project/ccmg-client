import '../../domain/entities/essay_entity.dart';

class EssayPromptModel extends EssayPrompt {
  EssayPromptModel({
    required super.id,
    required super.content,
    required super.keywords,
    required super.category,
    required super.isVerified,
  });

  factory EssayPromptModel.fromJson(Map<String, dynamic> json) {
    return EssayPromptModel(
      id: json['_id'] ?? '',
      content: json['content'] ?? '',
      keywords: json['keywords'] != null ? List<String>.from(json['keywords']) : [],
      category: json['category'] ?? 'CO_SO', // Mặc định là CO_SO nếu null
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'content': content,
      'keywords': keywords,
      'category': category,
      'isVerified': isVerified,
    };
  }
}
