import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../constants/storage_keys.dart';

/// Describes the real authentication capabilities reported by the device OS.
class DeviceAuthCapability {
  const DeviceAuthCapability({
    required this.isDeviceSecure,
    required this.hasFace,
    required this.hasFingerprint,
    required this.hasIris,
    required this.hasStrongBiometric,
    required this.hasNativeDeviceCredential,
  });

  const DeviceAuthCapability.none()
    : isDeviceSecure = false,
      hasFace = false,
      hasFingerprint = false,
      hasIris = false,
      hasStrongBiometric = false,
      hasNativeDeviceCredential = false;

  final bool isDeviceSecure;
  final bool hasFace;
  final bool hasFingerprint;
  final bool hasIris;
  final bool hasStrongBiometric;
  final bool hasNativeDeviceCredential;

  bool get hasBiometrics =>
      hasFace || hasFingerprint || hasIris || hasStrongBiometric;

  /// Human-readable description of the active device security options.
  String get subtitle {
    if (!isDeviceSecure) {
      return 'No screen lock set on this device';
    }
    if (hasFace && hasFingerprint) {
      return 'Fingerprint or Face Unlock';
    }
    if (hasFace) {
      return 'Face ID / Face Unlock';
    }
    if (hasFingerprint) {
      return 'Fingerprint Unlock';
    }
    if (hasIris) {
      return 'Iris Unlock';
    }
    if (hasStrongBiometric) {
      return 'Device biometric unlock';
    }
    return 'Device PIN, pattern, or password';
  }

  String get shortStatusLabel {
    if (!isDeviceSecure) return 'Not Set Up';
    if (hasBiometrics) return 'Available';
    return 'Screen Lock';
  }
}

enum DeviceAuthStatus {
  authenticated,
  cancelled,
  noScreenLock,
  notAvailable,
  lockedOut,
  error,
}

/// Truthful result returned from a biometric or device-credential prompt.
class DeviceAuthResult {
  const DeviceAuthResult({required this.status, this.message});

  final DeviceAuthStatus status;
  final String? message;

  bool get isSuccess => status == DeviceAuthStatus.authenticated;
  bool get needsSecuritySettings => status == DeviceAuthStatus.noScreenLock;
}

/// Unified cross-device biometric and screen-lock verification service.
///
/// Strategy:
/// 1. Detect real capabilities via `local_auth` AND native Android
///    `KeyguardManager.isDeviceSecure`.
/// 2. On devices with biometrics (fingerprint/Face ID/iris), prompt via
///    `local_auth` with `biometricOnly: false` so PIN/passcode fallback works.
/// 3. On Android devices without a biometric hardware service (e.g. Android 10
///    MIUI devices such as Redmi 8A Dual where `BiometricService` is absent) or
///    when `local_auth` throws `NotAvailable`/`no_fragment_activity`, fall back
///    directly to native `KeyguardManager.createConfirmDeviceCredentialIntent`.
/// 4. Never silently treat a cancellation or error as success.
class DeviceAuthService {
  DeviceAuthService({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  static const MethodChannel _channel = MethodChannel(
    'com.truelern.app/device_auth',
  );

  final LocalAuthentication _localAuth;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> _checkAndroidDeviceSecure() async {
    if (!_isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('isDeviceSecure');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<DeviceAuthCapability> getCapability() async {
    bool localAuthSupported = false;
    bool hasFace = false;
    bool hasFingerprint = false;
    bool hasIris = false;
    bool hasStrong = false;

    try {
      localAuthSupported = await _localAuth.isDeviceSupported();
    } catch (_) {
      localAuthSupported = false;
    }

    if (localAuthSupported) {
      try {
        final types = await _localAuth.getAvailableBiometrics();
        hasFace = types.contains(BiometricType.face);
        hasFingerprint = types.contains(BiometricType.fingerprint);
        hasIris = types.contains(BiometricType.iris);
        hasStrong = types.contains(BiometricType.strong);
      } catch (_) {
        // Biometric enumeration can fail on MIUI / older Android builds while
        // device PIN/pattern/password lock still works.
      }
    }

    final nativeSecure = await _checkAndroidDeviceSecure();
    final isSecure = localAuthSupported || nativeSecure;

    return DeviceAuthCapability(
      isDeviceSecure: isSecure,
      hasFace: hasFace,
      hasFingerprint: hasFingerprint,
      hasIris: hasIris,
      hasStrongBiometric: hasStrong,
      hasNativeDeviceCredential: nativeSecure,
    );
  }

  Future<DeviceAuthResult> authenticate({
    String title = 'Unlock TrueLern',
    String reason =
        'Verify your identity with biometrics or your device screen lock',
  }) async {
    final capability = await getCapability();
    if (!capability.isDeviceSecure) {
      return const DeviceAuthResult(
        status: DeviceAuthStatus.noScreenLock,
        message:
            'No screen lock (PIN, pattern, password, or biometric) is set on this device. Set one in Settings to enable app lock.',
      );
    }

    // On Android devices with no enrolled biometrics (e.g. devices without
    // biometric hardware / missing BiometricService), invoke KeyguardManager
    // directly for reliable PIN/pattern/password verification.
    if (_isAndroid &&
        !capability.hasBiometrics &&
        capability.hasNativeDeviceCredential) {
      return _authenticateAndroidCredential(title: title, subtitle: reason);
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      if (authenticated) {
        return const DeviceAuthResult(status: DeviceAuthStatus.authenticated);
      }
      return const DeviceAuthResult(
        status: DeviceAuthStatus.cancelled,
        message: 'Verification was not completed.',
      );
    } on PlatformException catch (error) {
      final code = error.code.toLowerCase();

      if (code == 'lockedout' || code == 'permanentlylockedout') {
        return DeviceAuthResult(
          status: DeviceAuthStatus.lockedOut,
          message:
              error.message?.trim().isNotEmpty == true
                  ? error.message!
                  : 'Too many failed attempts. Unlock your phone and try again.',
        );
      }

      final shouldFallbackToKeyguard =
          _isAndroid &&
          (code == 'notavailable' ||
              code == 'notenrolled' ||
              code == 'passcodenotset' ||
              code == 'otheroperatingsystem' ||
              code == 'no_fragment_activity');

      if (shouldFallbackToKeyguard) {
        return _authenticateAndroidCredential(title: title, subtitle: reason);
      }

      if (code == 'passcodenotset' || code == 'notenrolled') {
        return const DeviceAuthResult(
          status: DeviceAuthStatus.noScreenLock,
          message:
              'No screen lock or biometric is enrolled on this device. Set one in Settings first.',
        );
      }

      return DeviceAuthResult(
        status: DeviceAuthStatus.error,
        message:
            error.message?.trim().isNotEmpty == true
                ? error.message!
                : 'Unable to verify device biometrics or screen lock.',
      );
    } catch (_) {
      if (_isAndroid && capability.hasNativeDeviceCredential) {
        return _authenticateAndroidCredential(title: title, subtitle: reason);
      }
      return const DeviceAuthResult(
        status: DeviceAuthStatus.error,
        message: 'Unable to verify device biometrics or screen lock.',
      );
    }
  }

  Future<DeviceAuthResult> _authenticateAndroidCredential({
    required String title,
    required String subtitle,
  }) async {
    try {
      final response = await _channel
          .invokeMapMethod<String, dynamic>('authenticateDeviceCredential', {
            'title': title,
            'subtitle': subtitle,
          });
      final status = response?['status']?.toString() ?? 'error';
      final message = response?['message']?.toString();
      switch (status) {
        case 'authenticated':
          return const DeviceAuthResult(status: DeviceAuthStatus.authenticated);
        case 'cancelled':
          return DeviceAuthResult(
            status: DeviceAuthStatus.cancelled,
            message: message ?? 'Verification was cancelled.',
          );
        case 'noScreenLock':
          return DeviceAuthResult(
            status: DeviceAuthStatus.noScreenLock,
            message:
                message ??
                'No screen lock is configured on this device. Set one in Settings first.',
          );
        default:
          return DeviceAuthResult(
            status: DeviceAuthStatus.error,
            message: message ?? 'Device lock verification failed.',
          );
      }
    } on PlatformException catch (error) {
      return DeviceAuthResult(
        status: DeviceAuthStatus.error,
        message:
            error.message?.trim().isNotEmpty == true
                ? error.message!
                : 'Unable to open device lock verification.',
      );
    } catch (_) {
      return const DeviceAuthResult(
        status: DeviceAuthStatus.error,
        message: 'Unable to open device lock verification.',
      );
    }
  }

  Future<bool> openSecuritySettings() async {
    if (!_isAndroid) return false;
    try {
      final opened = await _channel.invokeMethod<bool>('openSecuritySettings');
      return opened ?? false;
    } catch (_) {
      return false;
    }
  }
}

final deviceAuthServiceProvider = Provider<DeviceAuthService>((ref) {
  return DeviceAuthService();
});

/// Dedicated persistence contract for the opt-in device-lock startup gate so
/// auth and security screens stay testable without expanding
/// [SecureStorageService] for unrelated feature fakes.
abstract interface class DeviceLockPreferenceStore {
  Future<bool> isEnabled();
  Future<void> setEnabled(bool enabled);
}

class SecureDeviceLockPreferenceStore implements DeviceLockPreferenceStore {
  const SecureDeviceLockPreferenceStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isEnabled() async {
    try {
      return (await _storage.read(key: StorageKeys.biometricEnabled)) == 'true';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    await _storage.write(
      key: StorageKeys.biometricEnabled,
      value: enabled ? 'true' : 'false',
    );
  }
}

final deviceLockPreferenceStoreProvider = Provider<DeviceLockPreferenceStore>((
  ref,
) {
  return const SecureDeviceLockPreferenceStore();
});
