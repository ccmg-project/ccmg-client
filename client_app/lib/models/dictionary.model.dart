class DictionaryTerm {
  final String term;
  final String definition;

  DictionaryTerm({
    required this.term,
    required this.definition,
  });

  factory DictionaryTerm.fromMap(Map<String, dynamic> data) {
    return DictionaryTerm(
      term: data['term'] ?? '',
      definition: data['definition'] ?? '',
    );
  }
}