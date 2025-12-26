import 'package:flutter/foundation.dart';

import '../../domain/entities/character_entity.dart';
import '../../domain/repositories/characters_repository.dart';
import '../../../../core/utils/app_logger.dart';

// UI state holder for the Characters screen.
// Handles:
// - initial load
// - pagination
// - offline cache fallback
// - one-time snackbar messages
class CharactersNotifier extends ChangeNotifier {
  final CharactersRepository _repository;

  CharactersNotifier(this._repository);

  final List<CharacterEntity> _items = <CharacterEntity>[];
  bool _isLoading = false;
  String? _errorMessage;
  String? _snackMessage;
  bool _offlinePaginationDisabled = false;
  int _page = 1;
  bool _hasMore = true;

  List<CharacterEntity> get items => List<CharacterEntity>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  String? get snackMessage => _snackMessage;

  void clearSnackMessage() {
    if (_snackMessage == null) {
      return;
    }
    _snackMessage = null;
    notifyListeners();
  }

  Future<void> init() async {
    if (_items.isNotEmpty) {
      return;
    }

    await refresh();
  }

  Future<void> refresh() async {
    AppLogger.d('refresh()', tag: 'CHAR_NOTIFIER');
    _page = 1;
    _hasMore = true;
    _offlinePaginationDisabled = false;
    _items.clear();
    _errorMessage = null;
    notifyListeners();

    await loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) {
      AppLogger.d('loadNextPage skipped (isLoading=$_isLoading, hasMore=$_hasMore)', tag: 'CHAR_NOTIFIER');
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      AppLogger.d('loadNextPage page=$_page', tag: 'CHAR_NOTIFIER');
      final newItems = await _repository.fetchCharacters(page: _page);

      if (newItems.isEmpty) {
        AppLogger.d('No more items (empty page).', tag: 'CHAR_NOTIFIER');
        _hasMore = false;
      } else {
        _items.addAll(newItems);
        AppLogger.d('Appended ${newItems.length}. Total=${_items.length}', tag: 'CHAR_NOTIFIER');
        _snackMessage = _page == 1 ? 'Characters loaded' : 'More characters loaded';
        _page += 1;
      }
    } catch (e) {
      if (_items.isEmpty) {
        AppLogger.e('Initial load failed; trying cache', tag: 'CHAR_NOTIFIER', error: e);
        _errorMessage = e.toString();
        try {
          final cached = await _repository.getCachedCharacters();
          _items.addAll(cached);
          _hasMore = false;
          if (_items.isNotEmpty) {
            AppLogger.d('Loaded ${_items.length} items from cache', tag: 'CHAR_NOTIFIER');
            _snackMessage = 'No internet. Showing cached data';
            _errorMessage = null;
          }
        } catch (_) {}
      } else {
        AppLogger.e('Pagination failed; disabling pagination', tag: 'CHAR_NOTIFIER', error: e);
        _hasMore = false;
        _errorMessage = null;
        if (!_offlinePaginationDisabled) {
          _offlinePaginationDisabled = true;
          _snackMessage = 'No internet. Pagination disabled';
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
