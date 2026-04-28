import '../entities/dictionary_entity.dart';
import '../repositories/dictionary_repository.dart';

class GetDictionariesUseCase {
  final IDictionaryRepository repository;

  GetDictionariesUseCase(this.repository);

  Future<List<DictionaryEntity>> execute() {
    return repository.getDictionaries();
  }
}
