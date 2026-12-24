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

  // Keep translations as UTF-8 source text. This overrides the legacy table
  // values above, which were stored with mojibake and rendered incorrectly on
  // devices using Hindi, Arabic, or accented French text.
  static const Map<String, Map<String, String>> _utf8Table = {
    'home': {'hi': 'होम', 'ar': 'الرئيسية'},
    'my_classes': {'hi': 'मेरी कक्षाएँ', 'ar': 'صفوفي'},
    'assignments': {'hi': 'असाइनमेंट', 'ar': 'الواجبات'},
    'profile': {'hi': 'प्रोफ़ाइल', 'ar': 'الملف الشخصي'},
    'account_settings': {
      'hi': 'खाता सेटिंग्स',
      'fr': 'Paramètres',
      'ar': 'إعدادات الحساب',
    },
    'language': {'hi': 'भाषा', 'ar': 'اللغة'},
    'timezone': {'hi': 'समय क्षेत्र', 'ar': 'المنطقة الزمنية'},
    'app_theme': {'hi': 'ऐप थीम', 'fr': 'Thème', 'ar': 'مظهر التطبيق'},
    'notifications': {'hi': 'सूचनाएँ', 'ar': 'الإشعارات'},
    'profile_title': {
      'en': 'Profile',
      'hi': 'प्रोफ़ाइल',
      'es': 'Perfil',
      'fr': 'Profil',
      'ar': 'الملف الشخصي',
    },
    'account_overview': {
      'en': 'Account Overview',
      'hi': 'खाता अवलोकन',
      'es': 'Resumen de la cuenta',
      'fr': 'Aperçu du compte',
      'ar': 'نظرة عامة على الحساب',
    },
    'my_profile': {
      'en': 'My Profile',
      'hi': 'मेरी प्रोफ़ाइल',
      'es': 'Mi perfil',
      'fr': 'Mon profil',
      'ar': 'ملفي الشخصي',
    },
    'my_child': {
      'en': 'My Child',
      'hi': 'मेरा बच्चा',
      'es': 'Mi hijo',
      'fr': 'Mon enfant',
      'ar': 'طفلي',
    },
    'security_privacy': {
      'en': 'Security & Privacy',
      'hi': 'सुरक्षा और गोपनीयता',
      'es': 'Seguridad y privacidad',
      'fr': 'Sécurité et confidentialité',
      'ar': 'الأمان والخصوصية',
    },
    'invoices': {
      'en': 'Invoices',
      'hi': 'चालान',
      'es': 'Facturas',
      'fr': 'Factures',
      'ar': 'الفواتير',
    },
    'logout': {
      'en': 'Log Out',
      'hi': 'लॉग आउट',
      'es': 'Cerrar sesión',
      'fr': 'Se déconnecter',
      'ar': 'تسجيل الخروج',
    },
    'delete_account': {
      'en': 'Delete Account',
      'hi': 'खाता हटाएँ',
      'es': 'Eliminar cuenta',
      'fr': 'Supprimer le compte',
      'ar': 'حذف الحساب',
    },
    'personal': {
      'en': 'PERSONAL',
      'hi': 'व्यक्तिगत',
      'es': 'PERSONAL',
      'fr': 'PERSONNEL',
      'ar': 'شخصي',
    },
    'preferences': {
      'en': 'PREFERENCES',
      'hi': 'प्राथमिकताएँ',
      'es': 'PREFERENCIAS',
      'fr': 'PRÉFÉRENCES',
      'ar': 'التفضيلات',
    },
    'security': {
      'en': 'SECURITY',
      'hi': 'सुरक्षा',
      'es': 'SEGURIDAD',
      'fr': 'SÉCURITÉ',
      'ar': 'الأمان',
    },
    'account': {
      'en': 'ACCOUNT',
      'hi': 'खाता',
      'es': 'CUENTA',
      'fr': 'COMPTE',
      'ar': 'الحساب',
    },
    'name': {
      'en': 'Name',
      'hi': 'नाम',
      'es': 'Nombre',
      'fr': 'Nom',
      'ar': 'الاسم',
    },
    'email': {
      'en': 'Email',
      'hi': 'ईमेल',
      'es': 'Correo electrónico',
      'fr': 'E-mail',
      'ar': 'البريد الإلكتروني',
    },
    'whatsapp': {
      'en': 'WhatsApp',
      'hi': 'व्हाट्सऐप',
      'es': 'WhatsApp',
      'fr': 'WhatsApp',
      'ar': 'واتساب',
    },
    'login_methods': {
      'en': 'Login Methods',
      'hi': 'लॉगिन तरीके',
      'es': 'Métodos de inicio de sesión',
      'fr': 'Méthodes de connexion',
      'ar': 'طرق تسجيل الدخول',
    },
    'privacy_policy': {
      'en': 'Privacy Policy',
      'hi': 'गोपनीयता नीति',
      'es': 'Política de privacidad',
      'fr': 'Politique de confidentialité',
      'ar': 'سياسة الخصوصية',
    },
    'todays_class': {
      'en': "TODAY'S CLASS",
      'hi': 'आज की कक्षा',
      'es': 'CLASE DE HOY',
      'fr': "COURS D'AUJOURD'HUI",
      'ar': 'درس اليوم',
    },
    'schedule': {
      'en': 'Schedule',
      'hi': 'समय-सारणी',
      'es': 'Horario',
      'fr': 'Planning',
      'ar': 'الجدول',
    },
    'live_class': {
      'en': 'Live Class',
      'hi': 'लाइव कक्षा',
      'es': 'Clase en vivo',
      'fr': 'Cours en direct',
      'ar': 'حصة مباشرة',
    },
    'no_live_class': {
      'en': 'No live class today',
      'hi': 'आज कोई लाइव कक्षा नहीं है',
      'es': 'No hay clase en vivo hoy',
      'fr': "Pas de cours en direct aujourd'hui",
      'ar': 'لا توجد حصة مباشرة اليوم',
    },
    'check_schedule': {
      'en': 'Check upcoming classes in schedule',
      'hi': 'समय-सारणी में आगामी कक्षाएँ देखें',
      'es': 'Consulta las próximas clases en el horario',
      'fr': 'Consultez les prochains cours dans le planning',
      'ar': 'تحقق من الحصص القادمة في الجدول',
    },
    'join_class': {
      'en': 'Join Class',
      'hi': 'कक्षा में शामिल हों',
      'es': 'Unirse a la clase',
      'fr': 'Rejoindre le cours',
      'ar': 'انضم إلى الحصة',
    },
    'view_classes': {
      'en': 'View Classes',
      'hi': 'कक्षाएँ देखें',
      'es': 'Ver clases',
      'fr': 'Voir les cours',
      'ar': 'عرض الحصص',
    },
    'my_learning': {
      'en': 'My Learning',
      'hi': 'मेरी पढ़ाई',
      'es': 'Mi aprendizaje',
      'fr': 'Mon apprentissage',
      'ar': 'تعلمي',
    },
    'progress': {
      'en': 'Progress',
      'hi': 'प्रगति',
      'es': 'Progreso',
      'fr': 'Progression',
      'ar': 'التقدم',
    },
    'scheduled_class': {
      'en': 'Scheduled Class',
      'hi': 'निर्धारित कक्षा',
      'es': 'Clase programada',
      'fr': 'Cours programmé',
      'ar': 'حصة مجدولة',
    },
    'no_enrolled_courses': {
      'en': 'No enrolled courses',
      'hi': 'कोई नामांकित पाठ्यक्रम नहीं',
      'es': 'No hay cursos inscritos',
      'fr': 'Aucun cours inscrit',
      'ar': 'لا توجد دورات مسجلة',
    },
    'explore_courses': {
      'en': 'Explore available courses to enroll',
      'hi': 'नामांकन के लिए उपलब्ध पाठ्यक्रम देखें',
      'es': 'Explora los cursos disponibles para inscribirte',
      'fr': 'Découvrez les cours disponibles pour vous inscrire',
      'ar': 'استكشف الدورات المتاحة للتسجيل',
    },
    'instructor': {
      'en': 'Instructor',
      'hi': 'प्रशिक्षक',
      'es': 'Instructor',
      'fr': 'Formateur',
      'ar': 'المدرب',
    },
    'adventure_welcome': {
      'en': "Welcome! Let's go on today's adventure!",
      'hi': 'स्वागत है! आइए आज के सीखने के सफ़र पर चलें!',
      'es': '¡Bienvenido! ¡Comencemos la aventura de hoy!',
      'fr': "Bienvenue ! Partons pour l'aventure d'aujourd'hui !",
      'ar': 'مرحبًا! لننطلق في مغامرة اليوم!',
    },
    'adventure_greeting': {
      'en': "Hi, {name}! Let's go on today's adventure!",
      'hi': 'नमस्ते, {name}! आइए आज के सीखने के सफ़र पर चलें!',
      'es': '¡Hola, {name}! ¡Comencemos la aventura de hoy!',
      'fr': "Salut, {name} ! Partons pour l'aventure d'aujourd'hui !",
      'ar': 'مرحبًا {name}! لننطلق في مغامرة اليوم!',
    },
    'counselor_label': {
      'en': 'COUNSELOR',
      'hi': 'सलाहकार',
      'es': 'CONSEJERO',
      'fr': 'CONSEILLER',
      'ar': 'المستشار',
    },
    'support': {
      'en': 'Support',
      'hi': 'सहायता',
      'es': 'Soporte',
      'fr': 'Support',
      'ar': 'الدعم',
    },
    'book_guidance': {
      'en': 'Book guidance',
      'hi': 'मार्गदर्शन बुक करें',
      'es': 'Reservar orientación',
      'fr': 'Réserver un suivi',
      'ar': 'احجز استشارة',
    },
    'attendance_label': {
      'en': 'ATTENDANCE',
      'hi': 'उपस्थिति',
      'es': 'ASISTENCIA',
      'fr': 'PRÉSENCE',
      'ar': 'الحضور',
    },
    'assignments_label': {
      'en': 'ASSIGNMENTS',
      'hi': 'असाइनमेंट',
      'es': 'TAREAS',
      'fr': 'DEVOIRS',
      'ar': 'الواجبات',
    },
    'current_topic_label': {
      'en': 'CURRENT TOPIC',
      'hi': 'वर्तमान विषय',
      'es': 'TEMA ACTUAL',
      'fr': 'SUJET ACTUEL',
      'ar': 'الموضوع الحالي',
    },
    'pending': {
      'en': 'Pending',
      'hi': 'बाकी',
      'es': 'Pendiente',
      'fr': 'En attente',
      'ar': 'قيد الانتظار',
    },
    'no_attendance_history': {
      'en': 'No attendance history',
      'hi': 'उपस्थिति रिकॉर्ड नहीं है',
      'es': 'Sin historial de asistencia',
      'fr': 'Aucun historique de présence',
      'ar': 'لا يوجد سجل حضور',
    },
    'not_attempted_this_week': {
      'en': 'Not attempted this week',
      'hi': 'इस सप्ताह कोई कक्षा नहीं हुई',
      'es': 'Sin actividad esta semana',
      'fr': 'Aucune session cette semaine',
      'ar': 'لا توجد محاولات هذا الأسبوع',
    },
    'upcoming': {
      'en': 'Upcoming',
      'hi': 'आगामी',
      'es': 'Próximas',
      'fr': 'À venir',
      'ar': 'القادمة',
    },
    'completed': {
      'en': 'Completed',
      'hi': 'पूर्ण',
      'es': 'Completadas',
      'fr': 'Terminées',
      'ar': 'المكتملة',
    },
    'missed': {
      'en': 'Missed',
      'hi': 'छूटी हुई',
      'es': 'Perdidas',
      'fr': 'Manquées',
      'ar': 'الفائتة',
    },
    'cancelled': {
      'en': 'Cancelled',
      'hi': 'रद्द',
      'es': 'Canceladas',
      'fr': 'Annulées',
      'ar': 'الملغاة',
    },
    'all': {
      'en': 'All',
      'hi': 'सभी',
      'es': 'Todas',
      'fr': 'Tout',
      'ar': 'الكل',
    },
    'overdue': {
      'en': 'Overdue',
      'hi': 'समय समाप्त',
      'es': 'Atrasadas',
      'fr': 'En retard',
      'ar': 'المتأخرة',
    },
    'upcoming_events': {
      'en': 'Upcoming Events',
      'hi': 'आगामी सत्र',
      'es': 'Próximos eventos',
      'fr': 'Événements à venir',
      'ar': 'الجلسات القادمة',
    },
    'events_suffix': {
      'en': '{filter} Events',
      'hi': '{filter} सत्र',
      'es': 'Eventos: {filter}',
      'fr': 'Événements : {filter}',
      'ar': 'الجلسات ({filter})',
    },
    'no_classes_for': {
      'en': 'No Classes Scheduled for {name}',
      'hi': '{name} के लिए कोई कक्षा निर्धारित नहीं है',
      'es': 'No hay clases programadas para {name}',
      'fr': 'Aucun cours prévu pour {name}',
      'ar': 'لا توجد حصص مجدولة لـ {name}',
    },
    'no_classes': {
      'en': 'No Classes Scheduled',
      'hi': 'कोई कक्षा निर्धारित नहीं है',
      'es': 'No hay clases programadas',
      'fr': 'Aucun cours prévu',
      'ar': 'لا توجد حصص مجدولة',
    },
    'no_classes_for_desc': {
      'en': 'There are currently no live or upcoming sessions scheduled for {name}. Check back later or contact your academic counselor for updates.',
      'hi': 'फ़िलहाल {name} के लिए कोई लाइव या आगामी कक्षा निर्धारित नहीं है। बाद में देखें या अपडेट के लिए सलाहकार से संपर्क करें।',
      'es': 'Actualmente no hay sesiones en vivo ni próximas para {name}. Vuelve más tarde o contacta a tu consejero académico.',
      'fr': "Aucune session en direct ou à venir n'est prévue pour {name}. Revenez plus tard ou contactez votre conseiller.",
      'ar': 'لا توجد جلسات مباشرة أو قادمة مجدولة حاليًا لـ {name}. تحقق لاحقًا أو تواصل مع المستشار الأكاديمي.',
    },
    'no_classes_desc': {
      'en': 'There are currently no live or upcoming sessions scheduled. New sessions will appear here as soon as they are assigned by teachers.',
      'hi': 'फ़िलहाल कोई लाइव या आगामी कक्षा निर्धारित नहीं है। शिक्षकों द्वारा तय होते ही नई कक्षाएँ यहाँ दिखेंगी।',
      'es': 'Actualmente no hay sesiones en vivo ni próximas. Las nuevas sesiones aparecerán aquí cuando sean asignadas.',
      'fr': "Aucune session en direct ou à venir n'est prévue. Les nouvelles sessions apparaîtront ici dès qu'elles seront planifiées.",
      'ar': 'لا توجد جلسات مباشرة أو قادمة مجدولة حاليًا. ستظهر الجلسات الجديدة هنا فور تعيينها.',
    },
    'check_for_updates': {
      'en': 'Check for Updates',
      'hi': 'अपडेट जांचें',
      'es': 'Buscar actualizaciones',
      'fr': 'Actualiser',
      'ar': 'التحقق من التحديثات',
    },
    'explore_programs': {
      'en': 'Explore Programs',
      'hi': 'कार्यक्रम देखें',
      'es': 'Explorar programas',
      'fr': 'Explorer les programmes',
      'ar': 'استكشف البرامج',
    },
    'my_assignments': {
      'en': 'My Assignments',
      'hi': 'मेरे असाइनमेंट',
      'es': 'Mis tareas',
      'fr': 'Mes devoirs',
      'ar': 'واجباتي',
    },
    'no_assignments_found': {
      'en': 'No assignments found',
      'hi': 'कोई असाइनमेंट नहीं मिला',
      'es': 'No se encontraron tareas',
      'fr': 'Aucun devoir trouvé',
      'ar': 'لم يتم العثور على واجبات',
    },
    'no_assignments_desc': {
      'en': 'There are no assignments in this category.',
      'hi': 'इस श्रेणी में कोई असाइनमेंट नहीं है।',
      'es': 'No hay tareas en esta categoría.',
      'fr': 'Aucun devoir dans cette catégorie.',
      'ar': 'لا توجد واجبات في هذه الفئة.',
    },
    'upcoming_competitions': {
      'en': 'Upcoming Competitions',
      'hi': 'आगामी प्रतियोगिताएँ',
      'es': 'Próximas competencias',
      'fr': 'Compétitions à venir',
      'ar': 'المسابقات القادمة',
    },
    'competition_tag': {
      'en': 'COMPETITION',
      'hi': 'प्रतियोगिता',
      'es': 'COMPETENCIA',
      'fr': 'COMPÉTITION',
      'ar': 'مسابقة',
    },
    'register_now': {
      'en': 'Register Now',
      'hi': 'अभी पंजीकरण करें',
      'es': 'Regístrate ahora',
      'fr': "S'inscrire",
      'ar': 'سجل الآن',
    },
  };

  static String tr(String key, String languageCode) {
    final code = languageCode.trim().toLowerCase();
    return _utf8Table[key]?[code] ??
        _table[key]?[code] ??
        _table[key]?['en'] ??
        key;
  }
}
