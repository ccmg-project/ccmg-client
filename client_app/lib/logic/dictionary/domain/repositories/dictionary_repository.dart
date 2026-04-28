import '../entities/dictionary_entity.dart';

abstract class IDictionaryRepository {
  Future<List<DictionaryEntity>> getDictionaries();
}
