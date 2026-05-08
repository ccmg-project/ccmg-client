import '../../domain/entities/dictionary_entity.dart';

class DictionaryModel extends DictionaryEntity {
  DictionaryModel({
    required super.id,
    required super.term,
    required super.definition,
  });

  factory DictionaryModel.fromJson(Map<String, dynamic> json) {
    return DictionaryModel(
      id: json['_id'] ?? json['id'] ?? '',
      term: json['term'] ?? '',
      definition: json['definition'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'term': term,
      'definition': definition,
    };
  }

  // Helper method for legacy compatibility if needed
  factory DictionaryModel.fromDictionaryTerm(dynamic term) {
    return DictionaryModel(
      id: term.id,
      term: term.term,
      definition: term.definition,
    );
  }
}
