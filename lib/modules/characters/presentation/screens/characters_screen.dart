import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/presentation/notifiers/theme_notifier.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../favorites/presentation/notifiers/favorites_notifier.dart';
import '../notifiers/characters_notifier.dart';
import '../widgets/character_card.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  final ScrollController _controller = ScrollController();
  CharactersNotifier? _charactersNotifier;
  FavoritesNotifier? _favoritesNotifier;

  

  @override
  void initState() {
    super.initState();

    // Init data + subscribe to notifier events after first frame
    // (so context.read is safe).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppLogger.d('CharactersScreen init -> notifier.init()', tag: 'CHAR_UI');
      _charactersNotifier = context.read<CharactersNotifier>();
      _favoritesNotifier = context.read<FavoritesNotifier>();
      _charactersNotifier?.addListener(_onNotifierChanged);
      _favoritesNotifier?.addListener(_onNotifierChanged);

      _charactersNotifier?.init();
    });

    // Infinite scroll pagination trigger.
    _controller.addListener(() {
      final notifier = context.read<CharactersNotifier>();
      if (_controller.position.pixels >= _controller.position.maxScrollExtent * 0.9) {
        AppLogger.d('Scroll reached 90% -> loadNextPage()', tag: 'CHAR_UI');
        notifier.loadNextPage();
      }
    });
  }

  @override
  void dispose() {
    _charactersNotifier?.removeListener(_onNotifierChanged);
    _favoritesNotifier?.removeListener(_onNotifierChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final characters = context.watch<CharactersNotifier>();
    final favorites = context.watch<FavoritesNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Characters'),
        actions: [
          // Quick theme toggle (persisted).
          IconButton(
            onPressed: () => context.read<ThemeNotifier>().toggle(),
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          // Manual refresh (also available via pull-to-refresh).
          IconButton(
            onPressed: () {
              AppLogger.d('Refresh button -> refresh()', tag: 'CHAR_UI');
              characters.refresh();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () {
          AppLogger.d('Pull-to-refresh -> refresh()', tag: 'CHAR_UI');
          return characters.refresh();
        },
        child: Builder(
          builder: (context) {
            // Initial loading state.
            if (characters.items.isEmpty && characters.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Hard error state when we have nothing to show.
            if (characters.items.isEmpty && characters.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(characters.errorMessage ?? 'Error'),
                ),
              );
            }

            // Normal list state (+ trailing loader when paging).
            return ListView.builder(
              controller: _controller,
              itemCount: characters.items.length + (characters.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= characters.items.length) {
                  if (characters.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return const SizedBox.shrink();
                }

                final character = characters.items[index];
                final isFav = favorites.isFavorite(character.id);

                return CharacterCard(
                  character: character,
                  isFavorite: isFav,
                  // Star toggles favorites and triggers snackbar + animation.
                  onToggleFavorite: () => favorites.toggleFavorite(character.id),
                );
              },
            );
          },
        ),
      ),
    );
  }
  // Shows snackbars based on one-time messages emitted by notifiers.
  // After showing, we clear the message to avoid repeated snackbars.
  void _onNotifierChanged() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }

    final charactersMessage = _charactersNotifier?.snackMessage;
    if (charactersMessage != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(charactersMessage)));
      _charactersNotifier?.clearSnackMessage();
      return;
    }

    final favoritesMessage = _favoritesNotifier?.snackMessage;
    if (favoritesMessage != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(favoritesMessage)));
      _favoritesNotifier?.clearSnackMessage();
    }
  }
}
