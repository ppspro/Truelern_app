import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Requests runtime permissions used by notifications and live classes without
/// repeatedly prompting after the user permanently denies a permission.
/// File access uses the system file picker so broad storage permissions are
/// intentionally not requested.
class AppPermissionService {
  const AppPermissionService._();

  static Future<bool> _requestIfEligible(Permission permission) async {
    final status = await permission.status;
    if (status.isGranted || status.isLimited) return true;
    if (status.isPermanentlyDenied || status.isRestricted) return false;
    final updated = await permission.request();
    return updated.isGranted || updated.isLimited;
  }

  static Future<void> requestInitialPermissions(
    FlutterLocalNotificationsPlugin notifications,
  ) async {
    if (Platform.isAndroid) {
      final notifStatus = await Permission.notification.status;
      if (!notifStatus.isGranted && !notifStatus.isPermanentlyDenied) {
        await notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
      await _requestIfEligible(Permission.camera);
      await _requestIfEligible(Permission.microphone);
    } else if (Platform.isIOS) {
      final notifStatus = await Permission.notification.status;
      if (!notifStatus.isGranted && !notifStatus.isPermanentlyDenied) {
        await notifications
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
      await _requestIfEligible(Permission.camera);
      await _requestIfEligible(Permission.microphone);
    }
  }

  /// Requests photo library access on iOS only when a feature needs it.
  static Future<bool> ensurePhotoLibraryPermission(
    BuildContext context,
  ) async {
    if (!Platform.isIOS) return true;
    final status = await Permission.photos.status;
    if (status.isGranted || status.isLimited) return true;
    if (status.isPermanentlyDenied) {
      if (context.mounted) {
        await showOpenSettingsDialog(
          context,
          title: 'Photo Library Access Needed',
          message:
              'Please enable Photo Library permission in Settings to select images.',
        );
      }
      return false;
    }
    final result = await Permission.photos.request();
    if (result.isPermanentlyDenied && context.mounted) {
      await showOpenSettingsDialog(
        context,
        title: 'Photo Library Access Needed',
        message:
            'Please enable Photo Library permission in Settings to select images.',
      );
    }
    return result.isGranted || result.isLimited;
  }

  static Future<void> showOpenSettingsDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
