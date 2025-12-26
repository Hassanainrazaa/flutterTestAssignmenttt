import 'package:flutter/material.dart';

import '../../services/local_storage_service.dart';
import '../../utils/app_logger.dart';

// Global theme controller.
// Keeps ThemeMode in memory and persists it via LocalStorageService.
class ThemeNotifier extends ChangeNotifier {
  final LocalStorageService _localStorage;

  ThemeNotifier(this._localStorage);

  ThemeMode _themeMode = ThemeMode.system;

  // Current theme mode used by MaterialApp.
  ThemeMode get themeMode => _themeMode;

  // Load theme mode from storage on startup.
  Future<void> init() async {
    final stored = await _localStorage.getThemeMode();
    _themeMode = stored;
    AppLogger.d('init themeMode=$_themeMode', tag: 'THEME');
    notifyListeners();
  }

  // Toggle between light and dark modes (persisted).
  Future<void> toggle() async {
    final next = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _themeMode = next;
    AppLogger.d('toggle themeMode=$_themeMode', tag: 'THEME');
    notifyListeners();
    await _localStorage.saveThemeMode(next);
  }
}
