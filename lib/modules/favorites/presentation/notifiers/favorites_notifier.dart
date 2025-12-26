import 'package:flutter/foundation.dart';

import '../../../../core/services/local_storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../characters/domain/entities/character_entity.dart';

// UI state holder for favorites.
// Stores favorite character ids, handles persistence, sorting, and snackbar events.
enum FavoritesSort {
  name,
  status,
}

class FavoritesNotifier extends ChangeNotifier {
  final LocalStorageService _localStorage;

  FavoritesNotifier(this._localStorage);

  Set<int> _favoriteIds = <int>{};
  FavoritesSort _sort = FavoritesSort.name;
  String? _snackMessage;

  Set<int> get favoriteIds => _favoriteIds;
  FavoritesSort get sort => _sort;
  String? get snackMessage => _snackMessage;

  void clearSnackMessage() {
    if (_snackMessage == null) {
      return;
    }
    _snackMessage = null;
    notifyListeners();
  }

  Future<void> init() async {
    AppLogger.d('init()', tag: 'FAV_NOTIFIER');
    _favoriteIds = await _localStorage.getFavoriteCharacterIds();
    AppLogger.d('Loaded ${_favoriteIds.length} favorites', tag: 'FAV_NOTIFIER');
    notifyListeners();
  }

  bool isFavorite(int id) => _favoriteIds.contains(id);

  Future<void> toggleFavorite(int id) async {
    AppLogger.d('toggleFavorite(id=$id)', tag: 'FAV_NOTIFIER');
    final next = Set<int>.from(_favoriteIds);
    final wasFavorite = next.contains(id);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }

    _favoriteIds = next;
    _snackMessage = wasFavorite ? 'Removed from favorites' : 'Added to favorites';
    AppLogger.d(_snackMessage!, tag: 'FAV_NOTIFIER');
    notifyListeners();

    await _localStorage.saveFavoriteCharacterIds(_favoriteIds);
  }

  void setSort(FavoritesSort value) {
    if (_sort == value) {
      return;
    }
    _sort = value;
    notifyListeners();
  }

  List<CharacterEntity> buildFavorites(List<CharacterEntity> allCharacters) {
    final favorites = allCharacters.where((c) => _favoriteIds.contains(c.id)).toList();

    switch (_sort) {
      case FavoritesSort.name:
        favorites.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case FavoritesSort.status:
        favorites.sort((a, b) => a.status.toLowerCase().compareTo(b.status.toLowerCase()));
        break;
    }

    return favorites;
  }
}
