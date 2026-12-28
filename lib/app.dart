import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/services/app_locale_timezone.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/notification_permission_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/in_app_notification_capsule.dart';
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
  StreamSubscription<InAppNotificationEvent>? _inAppNotificationSub;
  InAppNotificationEvent? _activeNotification;
  Timer? _notificationTimer;
  bool _notificationsInitializedForSession = false;
  bool _initializingNotifications = false;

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
    _inAppNotificationSub = PushNotificationService.inAppNotifications.listen(
      _showInAppNotification,
    );

    LocalNotificationService.instance.setOnNotificationTap(
      _handleNotificationPayload,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(authControllerProvider) is Authenticated) {
        _initializeNotificationsForSession();
      }
    });
  }

  Future<void> _initializeNotificationsForSession() async {
    if (_notificationsInitializedForSession || _initializingNotifications) {
      return;
    }
    _initializingNotifications = true;
    try {
      await NotificationPermissionService.requestForDevice();
      if (!mounted) return;
      await PushNotificationService.initializeAndRegister(
        ref.read(apiClientProvider),
        onNotificationTap: _handleNotificationPayload,
      );
      _notificationsInitializedForSession = true;
    } catch (_) {
      // Keep non-blocking if permissions or Firebase init fail.
    } finally {
      _initializingNotifications = false;
    }
  }

  void _handleNotificationPayload(String? rawPayload) {
    final payload = rawPayload?.trim();
    if (payload == null || payload.isEmpty) return;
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
  }

  @override
  void dispose() {
    _sessionExpiredSub?.cancel();
    _inAppNotificationSub?.cancel();
    _notificationTimer?.cancel();
    super.dispose();
  }

  void _showInAppNotification(InAppNotificationEvent event) {
    if (!mounted) return;
    _notificationTimer?.cancel();
    setState(() => _activeNotification = event);
    _notificationTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _activeNotification = null);
    });
  }

  void _openInAppNotification(InAppNotificationEvent event) {
    _notificationTimer?.cancel();
    if (mounted) setState(() => _activeNotification = null);
    _handleNotificationPayload(event.payload);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next is Authenticated) {
        _initializeNotificationsForSession();
      } else if (next is Unauthenticated) {
        _notificationsInitializedForSession = false;
      }
    });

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
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            child ?? const SizedBox.shrink(),
            IgnorePointer(
              ignoring: _activeNotification == null,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.35),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: _activeNotification == null
                    ? const SizedBox.shrink(key: ValueKey('empty'))
                    : Align(
                        key: ValueKey(_activeNotification),
                        alignment: Alignment.topCenter,
                        child: InAppNotificationCapsule(
                          title: _activeNotification!.title,
                          body: _activeNotification!.body,
                          onTap: () =>
                              _openInAppNotification(_activeNotification!),
                          onDismiss: () {
                            _notificationTimer?.cancel();
                            if (mounted) {
                              setState(() => _activeNotification = null);
                            }
                          },
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
