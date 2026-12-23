import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Metadata sent when a mobile session is created so it is not labelled as a
/// browser with an unknown operating system.
class ClientDeviceMetadataService {
  const ClientDeviceMetadataService._();

  static Future<Map<String, String>> headers() async {
    final package = await PackageInfo.fromPlatform();
    final platform = Platform.isIOS
        ? 'iOS'
        : Platform.isAndroid
        ? 'Android'
        : Platform.operatingSystem;
    var device = platform;

    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        device = '${android.manufacturer} ${android.model}'.trim();
      } else if (Platform.isIOS) {
        final ios = await info.iosInfo;
        device = ios.name.trim().isEmpty ? ios.model : ios.name;
      }
    } catch (_) {
      // Keep the truthful platform fallback if device metadata is unavailable.
    }

    return {
      'X-Client-Platform': platform,
      'X-Client-Device': device,
      'X-App-Version': package.version,
      'User-Agent': 'TrueLernMobile/${package.version} ($platform; $device)',
    };
  }
}
