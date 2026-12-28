import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:truelearn/core/services/device_auth_service.dart';

class FakeLocalAuth extends Fake implements LocalAuthentication {
  FakeLocalAuth({
    this.supported = false,
    this.biometrics = const [],
    this.authResult = false,
    this.authError,
  });

  bool supported;
  List<BiometricType> biometrics;
  bool authResult;
  Object? authError;
  int authenticateCalls = 0;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => biometrics;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    authenticateCalls++;
    if (authError != null) throw authError!;
    return authResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.truelern.app/device_auth');

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('reports noScreenLock when neither local_auth nor Keyguard is secure', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isDeviceSecure') return false;
      return null;
    });

    final service = DeviceAuthService(localAuth: FakeLocalAuth(supported: false));
    final cap = await service.getCapability();
    expect(cap.isDeviceSecure, isFalse);
    expect(cap.subtitle, 'No screen lock set on this device');

    final res = await service.authenticate();
    expect(res.status, DeviceAuthStatus.noScreenLock);
    expect(res.needsSecuritySettings, isTrue);
  });

  test('falls back directly to Android KeyguardManager when no biometrics exist', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var keyguardCalled = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isDeviceSecure') return true;
      if (call.method == 'authenticateDeviceCredential') {
        keyguardCalled = true;
        return <String, dynamic>{'status': 'authenticated'};
      }
      return null;
    });

    final fakeLocalAuth = FakeLocalAuth(supported: true, biometrics: const []);
    final service = DeviceAuthService(localAuth: fakeLocalAuth);
    final cap = await service.getCapability();
    expect(cap.isDeviceSecure, isTrue);
    expect(cap.hasBiometrics, isFalse);
    expect(cap.subtitle, 'Device PIN, pattern, or password');

    final res = await service.authenticate();
    expect(res.isSuccess, isTrue);
    expect(keyguardCalled, isTrue);
    expect(fakeLocalAuth.authenticateCalls, 0);
  });

  test('uses KeyguardManager fallback when local_auth throws NotAvailable', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var keyguardCalled = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isDeviceSecure') return true;
      if (call.method == 'authenticateDeviceCredential') {
        keyguardCalled = true;
        return <String, dynamic>{'status': 'cancelled', 'message': 'Cancelled'};
      }
      return null;
    });

    final fakeLocalAuth = FakeLocalAuth(
      supported: true,
      biometrics: const [BiometricType.fingerprint],
      authError: PlatformException(code: 'NotAvailable'),
    );
    final service = DeviceAuthService(localAuth: fakeLocalAuth);
    final res = await service.authenticate();
    expect(keyguardCalled, isTrue);
    expect(res.status, DeviceAuthStatus.cancelled);
    expect(res.isSuccess, isFalse);
  });

  test('uses local_auth when biometrics are available and succeeds', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isDeviceSecure') return true;
      return null;
    });

    final fakeLocalAuth = FakeLocalAuth(
      supported: true,
      biometrics: const [BiometricType.fingerprint, BiometricType.face],
      authResult: true,
    );
    final service = DeviceAuthService(localAuth: fakeLocalAuth);
    final cap = await service.getCapability();
    expect(cap.subtitle, 'Fingerprint or Face Unlock');

    final res = await service.authenticate();
    expect(res.isSuccess, isTrue);
    expect(fakeLocalAuth.authenticateCalls, 1);
  });
}

