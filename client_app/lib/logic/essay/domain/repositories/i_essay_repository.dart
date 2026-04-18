import '../entities/essay_entity.dart';

abstract class IEssayRepository {
  Future<List<EssayPrompt>> getEssays();
}
