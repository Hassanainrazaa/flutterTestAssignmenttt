import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/presentation/notifiers/navigation_notifier.dart';
import '../../../../core/presentation/notifiers/theme_notifier.dart';
import '../../../characters/domain/entities/character_entity.dart';
import '../../../characters/presentation/notifiers/characters_notifier.dart';
import '../../../characters/presentation/widgets/character_card.dart';
import '../notifiers/favorites_notifier.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  FavoritesNotifier? _favoritesNotifier;
  CharactersNotifier? _charactersNotifier;
  NavigationNotifier? _navigationNotifier;

  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<CharacterEntity> _displayed = <CharacterEntity>[];

  bool _isVisible = false;

  // Snackbars are driven by FavoritesNotifier.snackMessage.
  // We clear the message after showing so the snackbar doesn't repeat.
  void _onFavoritesChanged() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    final msg = _favoritesNotifier?.snackMessage;
    if (msg == null) {
      return;
    }

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(msg)));
    _favoritesNotifier?.clearSnackMessage();
  }

  // When the Favorites tab becomes visible, we run a quick "entrance" animation.
  // This makes add/remove changes visible even if the user starred items on the
  // Characters tab (i.e. when Favorites was not visible at the time).
  void _animateEntrance() {
    final favorites = _favoritesNotifier;
    final characters = _charactersNotifier;
    final listState = _listKey.currentState;
    if (favorites == null || characters == null || listState == null) {
      return;
    }

    final desired = favorites.buildFavorites(characters.items);

    for (var i = _displayed.length - 1; i >= 0; i--) {
      final removed = _displayed.removeAt(i);
      listState.removeItem(
        i,
        (context, animation) {
          return FadeTransition(
            opacity: animation,
            child: SizeTransition(
              sizeFactor: animation,
              child: CharacterCard(
                character: removed,
                isFavorite: true,
                onToggleFavorite: () => favorites.toggleFavorite(removed.id),
              ),
            ),
          );
        },
        duration: const Duration(milliseconds: 120),
      );
    }

    for (var i = 0; i < desired.length; i++) {
      _displayed.insert(i, desired[i]);
      listState.insertItem(i, duration: const Duration(milliseconds: 260));
    }
  }

  // Called when the BottomNavigationBar index changes.
  // We only animate list changes while this screen is visible.
  void _onNavigationChanged() {
    final nav = _navigationNotifier;
    if (nav == null) {
      return;
    }

    final nowVisible = nav.index == 1;
    if (nowVisible == _isVisible) {
      return;
    }

    _isVisible = nowVisible;
    if (_isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animateEntrance();
      });
    }
  }

  // Keeps AnimatedList in sync with the current favorites set.
  // - When not visible: just updates the backing list silently.
  // - When visible: animates inserts/removals.
  void _syncFavoritesAnimated() {
    final favorites = _favoritesNotifier;
    final characters = _charactersNotifier;
    if (favorites == null || characters == null) {
      return;
    }

    if (!_isVisible) {
      _displayed
        ..clear()
        ..addAll(favorites.buildFavorites(characters.items));
      return;
    }

    final nextFavorites = favorites.buildFavorites(characters.items);

    final currentIds = _displayed.map((e) => e.id).toList();
    final nextIds = nextFavorites.map((e) => e.id).toList();

    for (var i = _displayed.length - 1; i >= 0; i--) {
      final id = _displayed[i].id;
      if (!nextIds.contains(id)) {
        final removed = _displayed.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) {
            return SizeTransition(
              sizeFactor: animation,
              child: FadeTransition(
                opacity: animation,
                child: CharacterCard(
                  character: removed,
                  isFavorite: true,
                  onToggleFavorite: () => favorites.toggleFavorite(id),
                ),
              ),
            );
          },
          duration: const Duration(milliseconds: 260),
        );
      }
    }

    for (var i = 0; i < nextFavorites.length; i++) {
      final item = nextFavorites[i];
      if (!currentIds.contains(item.id)) {
        _displayed.insert(i, item);
        _listKey.currentState?.insertItem(i, duration: const Duration(milliseconds: 260));
      }
    }

    if (_displayed.length == nextFavorites.length) {
      for (var i = 0; i < _displayed.length; i++) {
        final currentId = _displayed[i].id;
        if (currentId != nextIds[i]) {
          _displayed
            ..clear()
            ..addAll(nextFavorites);
          break;
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Read providers once and subscribe to their change events.
    _favoritesNotifier = context.read<FavoritesNotifier>();
    _charactersNotifier = context.read<CharactersNotifier>();
    _navigationNotifier = context.read<NavigationNotifier>();

    _favoritesNotifier?.addListener(_onFavoritesChanged);
    _favoritesNotifier?.addListener(_syncFavoritesAnimated);
    _charactersNotifier?.addListener(_syncFavoritesAnimated);
    _navigationNotifier?.addListener(_onNavigationChanged);

    _isVisible = _navigationNotifier?.index == 1;

    _displayed
      ..clear()
      ..addAll(_favoritesNotifier!.buildFavorites(_charactersNotifier!.items));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isVisible) {
        _animateEntrance();
      }
    });
  }

  @override
  void dispose() {
    _favoritesNotifier?.removeListener(_onFavoritesChanged);
    _favoritesNotifier?.removeListener(_syncFavoritesAnimated);
    _charactersNotifier?.removeListener(_syncFavoritesAnimated);
    _navigationNotifier?.removeListener(_onNavigationChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final characters = context.watch<CharactersNotifier>();
    final favorites = context.watch<FavoritesNotifier>();

    // Favorites are derived from (all loaded characters) + (favorite id set).
    final favoriteCharacters = favorites.buildFavorites(characters.items);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          // Theme toggle is global + persisted.
          IconButton(
            onPressed: () => context.read<ThemeNotifier>().toggle(),
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          // Sorting affects only this screen.
          PopupMenuButton<FavoritesSort>(
            initialValue: favorites.sort,
            onSelected: favorites.setSort,
            itemBuilder: (context) {
              return const [
                PopupMenuItem(
                  value: FavoritesSort.name,
                  child: Text('Sort by name'),
                ),
                PopupMenuItem(
                  value: FavoritesSort.status,
                  child: Text('Sort by status'),
                ),
              ];
            },
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (favoriteCharacters.isEmpty) {
            return const Center(child: Text('No favorites yet'));
          }

          return AnimatedList(
            key: _listKey,
            initialItemCount: _displayed.length,
            itemBuilder: (context, index, animation) {
              final character = _displayed[index];
              return SizeTransition(
                sizeFactor: animation,
                child: FadeTransition(
                  opacity: animation,
                  child: CharacterCard(
                    character: character,
                    isFavorite: true,
                    onToggleFavorite: () => favorites.toggleFavorite(character.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
