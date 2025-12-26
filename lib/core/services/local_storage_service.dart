import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

// Simple local persistence layer.
// We keep dependencies minimal by using SharedPreferences for:
// - cached characters
// - favorites ids
// - theme mode
class LocalStorageService {
  // Returns cached characters as raw JSON maps.
  // (Actual mapping into models/entities happens in the data layer.)
  Future<List<Map<String, dynamic>>> getCachedCharacters() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.cachedCharactersKey);
    if (raw == null || raw.isEmpty) {
      return <Map<String, dynamic>>[];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return <Map<String, dynamic>>[];
    }

    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // Saves characters cache (list of JSON maps) as a single JSON string.
  Future<void> saveCachedCharacters(List<Map<String, dynamic>> characters) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.cachedCharactersKey,
      jsonEncode(characters),
    );
  }

  // Favorites are stored as a string list for easy SharedPreferences support.
  Future<Set<int>> getFavoriteCharacterIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(AppConstants.favoriteCharacterIdsKey) ?? <String>[];
    return raw
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toSet();
  }

  // Persist favorites ids.
  Future<void> saveFavoriteCharacterIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConstants.favoriteCharacterIdsKey,
      ids.map((e) => e.toString()).toList(),
    );
  }

  // Load persisted theme mode.
  Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.themeModeKey);

    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  // Persist theme mode.
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();

    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    await prefs.setString(AppConstants.themeModeKey, value);
  }
}
