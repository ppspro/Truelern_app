import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const _kAppLanguageKey = 'truelern_app_language';
const _kAppTimezoneKey = 'truelern_app_timezone';

bool _tzInitialized = false;

void ensureTimezoneDatabaseInitialized() {
  if (_tzInitialized) return;
  tz_data.initializeTimeZones();
  _tzInitialized = true;
}

/// Converts any [DateTime] into the user's selected IANA timezone using the
/// Dart `timezone` package (falls back to UTC/local if an unknown zone is given).
tz.TZDateTime convertToAppTimezone(DateTime dateTime, String ianaTimezone) {
  ensureTimezoneDatabaseInitialized();
  try {
    final location = tz.getLocation(ianaTimezone.trim());
    return tz.TZDateTime.from(dateTime.toUtc(), location);
  } catch (_) {
    return tz.TZDateTime.from(dateTime.toUtc(), tz.UTC);
  }
}

/// Formats a [DateTime] into a concise readable string in [ianaTimezone].
String formatTimeInAppTimezone(DateTime dateTime, String ianaTimezone) {
  final zoned = convertToAppTimezone(dateTime, ianaTimezone);
  final hour12 = zoned.hour == 0
      ? 12
      : (zoned.hour > 12 ? zoned.hour - 12 : zoned.hour);
  final minute = zoned.minute.toString().padLeft(2, '0');
  final period = zoned.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$minute $period (${zoned.timeZoneName})';
}

/// Persisted app-wide language code (`en`, `hi`, `es`, `fr`, `ar`).
class AppLocaleController extends Notifier<Locale> {
  static const _storage = FlutterSecureStorage();
  static const supportedCodes = ['en', 'hi', 'es', 'fr', 'ar'];

  @override
  Locale build() {
    _restore();
    return const Locale('en');
  }

  Future<void> _restore() async {
    try {
      final saved = (await _storage.read(key: _kAppLanguageKey))
          ?.trim()
          .toLowerCase();
      if (saved != null && supportedCodes.contains(saved)) {
        state = Locale(saved);
      }
    } catch (_) {}
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code.trim().toLowerCase();
    final effective = supportedCodes.contains(normalized) ? normalized : 'en';
    state = Locale(effective);
    try {
      await _storage.write(key: _kAppLanguageKey, value: effective);
    } catch (_) {}
  }
}

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

/// Persisted app-wide IANA timezone (`UTC`, `Asia/Kolkata`, `America/Chicago`, ...).
class AppTimezoneController extends Notifier<String> {
  static const _storage = FlutterSecureStorage();

  @override
  String build() {
    ensureTimezoneDatabaseInitialized();
    _restore();
    return 'UTC';
  }

  Future<void> _restore() async {
    try {
      final saved = (await _storage.read(key: _kAppTimezoneKey))?.trim();
      if (saved != null && saved.isNotEmpty) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setTimezone(String ianaTimezone) async {
    final normalized = ianaTimezone.trim();
    if (normalized.isEmpty) return;
    ensureTimezoneDatabaseInitialized();
    try {
      tz.getLocation(normalized);
    } catch (_) {
      return;
    }
    state = normalized;
    try {
      await _storage.write(key: _kAppTimezoneKey, value: normalized);
    } catch (_) {}
  }
}

final appTimezoneProvider = NotifierProvider<AppTimezoneController, String>(
  AppTimezoneController.new,
);

/// Lightweight built-in string localization for key navigation & settings UI
/// so switching Language in Account Settings takes effect immediately without
/// requiring any backend translation service.
abstract final class AppStrings {
  static const Map<String, Map<String, String>> _table = {
    'home': {
      'en': 'Home',
      'hi': 'होम',
      'es': 'Inicio',
      'fr': 'Accueil',
      'ar': 'الرئيسية',
    },
    'my_classes': {
      'en': 'My Classes',
      'hi': 'मेरी कक्षाएँ',
      'es': 'Mis clases',
      'fr': 'Mes cours',
      'ar': 'فصولي',
    },
    'assignments': {
      'en': 'Assignments',
      'hi': 'असाइनमेंट',
      'es': 'Tareas',
      'fr': 'Devoirs',
      'ar': 'الواجبات',
    },
    'profile': {
      'en': 'Profile',
      'hi': 'प्रोफ़ाइल',
      'es': 'Perfil',
      'fr': 'Profil',
      'ar': 'الملف الشخصي',
    },
    'account_settings': {
      'en': 'Account Settings',
      'hi': 'खाता सेटिंग्स',
      'es': 'Ajustes de cuenta',
      'fr': 'Paramètres',
      'ar': 'إعدادات الحساب',
    },
    'language': {
      'en': 'Language',
      'hi': 'भाषा',
      'es': 'Idioma',
      'fr': 'Langue',
      'ar': 'اللغة',
    },
    'timezone': {
      'en': 'Timezone',
      'hi': 'समय क्षेत्र',
      'es': 'Zona horaria',
      'fr': 'Fuseau horaire',
      'ar': 'المنطقة الزمنية',
    },
    'app_theme': {
      'en': 'App Theme',
      'hi': 'ऐप थीम',
      'es': 'Tema',
      'fr': 'Thème',
      'ar': 'المظهر',
    },
    'notifications': {
      'en': 'Notifications',
      'hi': 'सूचनाएँ',
      'es': 'Notificaciones',
      'fr': 'Notifications',
      'ar': 'الإشعارات',
    },
  };

  static String tr(String key, String languageCode) {
    final code = languageCode.trim().toLowerCase();
    return _table[key]?[code] ?? _table[key]?['en'] ?? key;
  }
}
