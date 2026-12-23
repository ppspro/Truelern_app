import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class NotificationPermissionService {
  const NotificationPermissionService._();

  static Future<void> requestForDevice() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final status = await Permission.notification.status;
    if (!status.isGranted && !status.isPermanentlyDenied) {
      await Permission.notification.request();
    }
  }
}
