import '../../../../core/services/local_storage_service.dart';
import '../models/character_model.dart';

// Local data source for cached characters.
// Converts raw cached JSON maps into CharacterModel instances.
class CharactersLocalDataSource {
  final LocalStorageService _localStorage;

  CharactersLocalDataSource(this._localStorage);

  // Read cached characters from local storage.
  Future<List<CharacterModel>> getCachedCharacters() async {
    final cached = await _localStorage.getCachedCharacters();
    return cached.map(CharacterModel.fromCacheJson).toList();
  }

  // Persist characters cache.
  Future<void> saveCachedCharacters(List<CharacterModel> characters) async {
    await _localStorage.saveCachedCharacters(
      characters.map((e) => e.toCacheJson()).toList(),
    );
  }
}
