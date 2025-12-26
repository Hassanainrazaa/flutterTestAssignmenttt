import '../../domain/entities/character_entity.dart';
import '../../domain/repositories/characters_repository.dart';
import '../../../../core/utils/app_logger.dart';
import '../datasources/characters_local_data_source.dart';
import '../datasources/characters_remote_data_source.dart';
import '../models/character_model.dart';

// Repository implementation that combines remote API + local cache.
// Remote results are merged into cache by id.
class CharactersRepositoryImpl implements CharactersRepository {
  final CharactersRemoteDataSource _remote;
  final CharactersLocalDataSource _local;

  CharactersRepositoryImpl({
    required CharactersRemoteDataSource remote,
    required CharactersLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  @override
  Future<List<CharacterEntity>> fetchCharacters({required int page}) async {
    try {
      AppLogger.d('fetchCharacters(page=$page)', tag: 'CHAR_REPO');
      final remoteItems = await _remote.fetchCharacters(page: page);
      AppLogger.d('Remote returned ${remoteItems.length} items', tag: 'CHAR_REPO');

      // Merge remote items into local cache to support offline mode.
      final cached = await _local.getCachedCharacters();
      final byId = <int, CharacterModel>{
        for (final c in cached) c.id: c,
      };
      for (final c in remoteItems) {
        byId[c.id] = c;
      }

      final merged = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
      await _local.saveCachedCharacters(merged);
      AppLogger.d('Cache saved. Total cached=${merged.length}', tag: 'CHAR_REPO');

      return remoteItems;
    } catch (e) {
      AppLogger.e('fetchCharacters failed', tag: 'CHAR_REPO', error: e);
      rethrow;
    }
  }

  @override
  Future<List<CharacterEntity>> getCachedCharacters() async {
    return _local.getCachedCharacters();
  }
}
