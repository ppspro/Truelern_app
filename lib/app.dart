import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/services/app_locale_timezone.dart';
import 'core/services/local_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/controllers/auth_state.dart';

/// TrueLern application root widget.
///
/// Configures MaterialApp with centralized GoRouter, localization delegates,
/// and design system theme.
class TrueLernApp extends ConsumerStatefulWidget {
  const TrueLernApp({super.key});

  @override
  ConsumerState<TrueLernApp> createState() => _TrueLernAppState();
}

class _TrueLernAppState extends ConsumerState<TrueLernApp> {
  StreamSubscription<void>? _sessionExpiredSub;

  @override
  void initState() {
    super.initState();
    _sessionExpiredSub = sessionExpiredController.stream.listen((_) {
      if (!mounted) return;
      final authState = ref.read(authControllerProvider);
      if (authState is Authenticated) {
        ref.read(authControllerProvider.notifier).handleSessionExpired();
      }
    });

    LocalNotificationService.instance.setOnNotificationTap((payload) {
      final router = ref.read(routerProvider);
      if (payload.startsWith('demo:')) {
        final bookingId = payload.substring(5).trim();
        if (bookingId.isNotEmpty) {
          router.push('/parent/demo-class/waiting?bookingId=$bookingId');
        } else {
          router.go('/parent/demo-booking');
        }
        return;
      }
      if (payload.startsWith('/')) {
        router.push(payload);
      }
    });
  }

  @override
  void dispose() {
    _sessionExpiredSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final theme = ref.watch(appThemeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'TrueLern',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('es'),
        Locale('fr'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (resolved, supported) {
        if (resolved != null) {
          for (final s in supported) {
            if (s.languageCode == resolved.languageCode) return s;
          }
        }
        return const Locale('en');
      },
      routerConfig: router,
    );
  }
}
