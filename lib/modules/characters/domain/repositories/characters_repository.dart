import '../entities/character_entity.dart';

// Repository contract for the characters feature.
// Presentation depends on this interface, not on data implementations.
abstract class CharactersRepository {
  // Fetch characters from remote API for a given page.
  Future<List<CharacterEntity>> fetchCharacters({required int page});

  // Read locally cached characters (used for offline mode).
  Future<List<CharacterEntity>> getCachedCharacters();
}
