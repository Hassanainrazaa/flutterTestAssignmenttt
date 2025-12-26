# Rick & Morty Characters (Flutter Test)

This is a small Flutter app built as a test assignment using **The Rick and Morty API**.
It lets you browse characters with pagination, mark favorites, and keep working even if you go offline.

## What you can do in the app

- **Characters list**
  - Loads characters from the Rick & Morty REST API.
  - Infinite scroll pagination (loads next page near the end).
  - Pull-to-refresh.

- **Favorites**
  - Tap the ⭐ icon on a character card to add/remove it from favorites.
  - Favorites are persisted locally.
  - Sort favorites by **name** or **status**.

- **Offline mode**
  - Already loaded characters are cached locally.
  - If there is no internet connection on the first load, the app shows cached data.
  - When offline, pagination is disabled to avoid repeating cached data.

- **Theme**
  - Light/Dark theme toggle (persisted).

- **Animations & UX**
  - Star icon toggling is animated.
  - Favorites list uses AnimatedList transitions when adding/removing.
  - Snackbars appear for important events (loaded data, offline mode, favorites added/removed).

## API

- Base URL: `https://rickandmortyapi.com/api`
- Characters endpoint: `GET /character?page=<page>`

Pagination details are handled automatically. The API returns **404** when there are no more pages; we treat that as “end of list”.

## Project structure (high level)

The project is structured to stay clean and readable:

```
lib/
  core/
    constants/
    di/
    presentation/
    services/
    utils/
  modules/
    characters/
      data/
      domain/
      presentation/
    favorites/
      presentation/
```

### `core/`
Shared code used by multiple modules:

- **DI / Providers**: `core/di/app_providers.dart`
- **Local storage**: `core/services/local_storage_service.dart` (SharedPreferences)
- **App shell**: `core/presentation/app_shell.dart` (BottomNavigationBar)
- **Notifiers**: `ThemeNotifier`, `NavigationNotifier`
- **Debug logging**: `core/utils/app_logger.dart`

### `modules/characters/`
Characters feature:

- **data**: REST calls + cache mapping
- **domain**: entity + repository contract
- **presentation**: `CharactersNotifier`, `CharactersScreen`, `CharacterCard`

### `modules/favorites/`
Favorites feature:

- `FavoritesNotifier` stores favorite ids + sorting and persists them.
- `FavoritesScreen` shows an animated favorites list.

## State management

The app uses **Provider + ChangeNotifier** everywhere.

- `CharactersNotifier` = characters list state, pagination, offline fallback, snack messages
- `FavoritesNotifier` = favorites state, sorting, persistence, snack messages
- `ThemeNotifier` = theme mode toggle + persistence
- `NavigationNotifier` = bottom tab index

## Debug logging

Logging is done via `AppLogger` and is enabled only in **debug builds**.
Look for tags like:

- `CHAR_API`, `CHAR_REPO`, `CHAR_NOTIFIER`, `CHAR_UI`
- `FAV_NOTIFIER`
- `THEME`

## How to run

1) Install dependencies

```bash
flutter pub get
```

2) Run the app

```bash
flutter run
```

Optional: static analysis

```bash
flutter analyze
```

## Notes

- Dependencies are intentionally minimal (`http`, `provider`, `shared_preferences`).
- The UI is kept simple and readable, with small UX improvements (snackbars + animations).
