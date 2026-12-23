import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_keys.dart';

/// Persists the user's dark mode preference locally via [FlutterSecureStorage].
///
/// Kept independent of auth session clearing so appearance preferences
/// survive sign-outs and app restarts.
abstract final class ThemePreferenceStorage {
  static ThemeMode _cachedThemeMode = ThemeMode.system;

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    wOptions: WindowsOptions(),
  );

  /// Synchronously returns the last loaded or saved [ThemeMode].
  static ThemeMode get cachedThemeMode => _cachedThemeMode;

  /// Loads the persisted [ThemeMode] from secure storage before app startup.
  static Future<ThemeMode> load() async {
    try {
      final raw = await _storage.read(key: StorageKeys.darkMode);
      _cachedThemeMode = switch (raw) {
        'dark' || 'true' => ThemeMode.dark,
        'light' || 'false' => ThemeMode.light,
        _ => ThemeMode.system,
      };
    } catch (_) {
      _cachedThemeMode = ThemeMode.system;
    }
    return _cachedThemeMode;
  }

  /// Saves the dark mode flag to secure storage and updates the cache.
  static Future<void> save(ThemeMode mode) async {
    _cachedThemeMode = mode;
    try {
      await _storage.write(
        key: StorageKeys.darkMode,
        value: switch (mode) {
          ThemeMode.dark => 'dark',
          ThemeMode.light => 'light',
          _ => 'system',
        },
      );
    } catch (_) {}
  }

  /// Resets the in-memory cache (primarily for unit tests).
  @visibleForTesting
  static void resetCacheForTest([ThemeMode mode = ThemeMode.system]) {
    _cachedThemeMode = mode;
  }
}
