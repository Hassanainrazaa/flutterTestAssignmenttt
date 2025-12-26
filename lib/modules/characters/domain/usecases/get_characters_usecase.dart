import '../entities/character_entity.dart';
import '../repositories/characters_repository.dart';

// Use case wrapper for fetching characters.
// In this project it's a thin wrapper (kept for clean architecture consistency).
class GetCharactersUseCase {
  final CharactersRepository _repository;

  GetCharactersUseCase(this._repository);

  // Fetch a page of characters.
  Future<List<CharacterEntity>> call({required int page}) {
    return _repository.fetchCharacters(page: page);
  }
}
