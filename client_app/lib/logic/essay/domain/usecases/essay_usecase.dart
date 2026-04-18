import '../entities/essay_entity.dart';
import '../repositories/i_essay_repository.dart';

class GetEssaysUseCase {
  final IEssayRepository repository;

  GetEssaysUseCase(this.repository);

  Future<List<EssayPrompt>> call() async {
    return await repository.getEssays();
  }
}
