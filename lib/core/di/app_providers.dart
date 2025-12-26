import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../services/local_storage_service.dart';
import '../presentation/notifiers/navigation_notifier.dart';
import '../presentation/notifiers/theme_notifier.dart';
import '../../modules/characters/data/datasources/characters_local_data_source.dart';
import '../../modules/characters/data/datasources/characters_remote_data_source.dart';
import '../../modules/characters/data/repositories/characters_repository_impl.dart';
import '../../modules/characters/presentation/notifiers/characters_notifier.dart';
import '../../modules/favorites/presentation/notifiers/favorites_notifier.dart';

// Central place where we wire app-wide dependencies.
// Everything registered here becomes available via Provider throughout the app.
class AppProviders {
  static List<SingleChildWidget> build() {
    // Shared local storage instance used by multiple features.
    final localStorage = LocalStorageService();

    // Characters feature dependencies.
    final charactersRemote = CharactersRemoteDataSource();
    final charactersLocal = CharactersLocalDataSource(localStorage);
    final charactersRepository = CharactersRepositoryImpl(
      remote: charactersRemote,
      local: charactersLocal,
    );

    return <SingleChildWidget>[
      // Bottom navigation state.
      ChangeNotifierProvider<NavigationNotifier>(
        create: (_) => NavigationNotifier(),
      ),
      // Global theme state (persisted).
      ChangeNotifierProvider<ThemeNotifier>(
        create: (_) => ThemeNotifier(localStorage)..init(),
      ),
      // Characters list + pagination state.
      ChangeNotifierProvider<CharactersNotifier>(
        create: (_) => CharactersNotifier(charactersRepository),
      ),
      // Favorites state (persisted).
      ChangeNotifierProvider<FavoritesNotifier>(
        create: (_) => FavoritesNotifier(localStorage)..init(),
      ),
    ];
  }
}
