import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/app_permission_service.dart';
import 'core/services/local_notification_service.dart';
import 'core/storage/theme_preference_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemePreferenceStorage.load();
  await LocalNotificationService.instance.initialize();

  runApp(const ProviderScope(child: TrueLernApp()));

  WidgetsBinding.instance.addPostFrameCallback((_) {
    AppPermissionService.requestInitialPermissions(
      LocalNotificationService.instance.plugin,
    );
  });
}
