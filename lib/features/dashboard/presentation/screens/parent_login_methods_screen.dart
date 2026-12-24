import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/services/device_auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../controllers/login_methods_controller.dart';
import '../controllers/login_methods_state.dart';
import '../widgets/parent_hamburger_drawer.dart';

/// Parent Login Methods Screen connected to real TrueLern Backend API
/// and live device lock / biometric capabilities.
class ParentLoginMethodsScreen extends ConsumerStatefulWidget {
  const ParentLoginMethodsScreen({super.key});

  @override
  ConsumerState<ParentLoginMethodsScreen> createState() =>
      _ParentLoginMethodsScreenState();
}

class _ParentLoginMethodsScreenState
    extends ConsumerState<ParentLoginMethodsScreen> {
  static const _svgWhatsApp = 'assets/icons/login_whatsapp.svg';
  static const _svgEmail = 'assets/icons/login_email.svg';
  static const _svgBiometric = 'assets/icons/login_biometric.svg';
  static const _svgLock = 'assets/icons/login_lock.svg';

  DeviceAuthCapability _capability = const DeviceAuthCapability.none();
  bool _deviceAuthLoaded = false;
  bool _deviceLockEnabled = false;
  bool _deviceAuthBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(loginMethodsControllerProvider.notifier).loadLoginMethods();
      _loadDeviceSecurity();
    });
  }

  Future<void> _loadDeviceSecurity() async {
    final deviceAuth = ref.read(deviceAuthServiceProvider);
    final prefs = ref.read(deviceLockPreferenceStoreProvider);
    final capability = await deviceAuth.getCapability();
    final enabled = await prefs.isEnabled();
    if (!mounted) return;
    setState(() {
      _capability = capability;
      _deviceLockEnabled = enabled && capability.isDeviceSecure;
      _deviceAuthLoaded = true;
    });
  }

  Future<void> _showNoScreenLockDialog() async {
    final deviceAuth = ref.read(deviceAuthServiceProvider);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Screen lock required'),
        content: const Text(
          'Set a PIN, pattern, password, fingerprint, or Face Unlock in your phone settings first to protect TrueLern.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final opened = await deviceAuth.openSecuritySettings();
              if (!opened && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Open your device Settings > Security to set a screen lock.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeviceLockTap() async {
    if (_deviceAuthBusy) return;
    final prefs = ref.read(deviceLockPreferenceStoreProvider);
    final deviceAuth = ref.read(deviceAuthServiceProvider);

    if (!_capability.isDeviceSecure) {
      await _showNoScreenLockDialog();
      return;
    }

    if (_deviceLockEnabled) {
      await prefs.setEnabled(false);
      if (!mounted) return;
      setState(() => _deviceLockEnabled = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device lock login disabled.')),
      );
      return;
    }

    setState(() => _deviceAuthBusy = true);
    try {
      final result = await deviceAuth.authenticate(
        title: 'Enable TrueLern Lock',
        reason: 'Confirm your biometrics or device screen lock to enable quick unlock',
      );
      if (!mounted) return;
      if (result.isSuccess) {
        await prefs.setEnabled(true);
        if (!mounted) return;
        setState(() => _deviceLockEnabled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric login enabled for next app startup.'),
          ),
        );
      } else if (result.needsSecuritySettings) {
        await _showNoScreenLockDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.message ?? 'Device lock was not enabled because verification was not completed.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _deviceAuthBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginMethodsControllerProvider);

    final pinAvailable = _deviceAuthLoaded && _capability.isDeviceSecure;
    final bioAvailable = _deviceAuthLoaded && _capability.hasBiometrics;

    final pinSubtitle = !_deviceAuthLoaded
        ? 'Checking device screen lock...'
        : pinAvailable
        ? (_deviceLockEnabled
              ? 'Enabled for app startup unlock'
              : 'Tap to enable PIN, pattern, or password lock')
        : 'No screen lock set on this device';

    final pinBadge = !_deviceAuthLoaded
        ? 'Checking'
        : pinAvailable
        ? (_deviceLockEnabled ? 'Enabled' : 'Available')
        : 'Not Set Up';

    final bioSubtitle = !_deviceAuthLoaded
        ? 'Checking biometric hardware...'
        : bioAvailable
        ? (_deviceLockEnabled
              ? '${_capability.subtitle} · Enabled'
              : _capability.subtitle)
        : 'Not available on this device';

    final bioBadge = !_deviceAuthLoaded
        ? 'Checking'
        : bioAvailable
        ? (_deviceLockEnabled ? 'Enabled' : 'Available')
        : 'Unavailable';

    final successColor = context.themed(
      const Color(0xFF10B981),
      AppDarkColors.success,
    );
    final successBg = context.themed(
      const Color(0x1A10B981),
      AppDarkColors.successBg,
    );
    final successBorder = context.themed(
      const Color(0x3310B981),
      AppDarkColors.success.withValues(alpha: 0.35),
    );
    final primaryColor = context.themed(
      const Color(0xFF3B82F6),
      AppDarkColors.primaryForeground,
    );
    final primaryBg = context.themed(
      const Color(0x1A3B82F6),
      AppDarkColors.infoBg,
    );
    final primaryBorder = context.themed(
      const Color(0x333B82F6),
      AppDarkColors.primary.withValues(alpha: 0.35),
    );
    final mutedColor = context.themed(
      const Color(0xFF6B7280),
      AppDarkColors.textSecondary,
    );
    final mutedBg = context.themed(
      const Color(0x1A9CA3AF),
      AppDarkColors.surfaceSecondary,
    );
    final mutedBorder = context.themed(
      const Color(0x339CA3AF),
      AppDarkColors.border,
    );

    final hasPhone =
        state is LoginMethodsLoaded && state.methods.phone.isNotEmpty;
    final hasEmail =
        state is LoginMethodsLoaded && state.methods.email.isNotEmpty;
    final hasPassword =
        state is LoginMethodsLoaded && state.methods.hasPassword;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutePaths.parentSecurityPrivacy);
        }
      },
      child: Scaffold(
        key: const Key('parent_login_methods_screen'),
        drawer: const ParentHamburgerDrawer(),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: context.themedColors(const [
                Color(0xFFF3E8FF),
                Color(0xFFE0F2FE),
                Color(0xFFFFFFFF),
              ], AppDarkColors.canvasGradient),
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildTopHeader(context),
                Expanded(
                  child: AppRefreshIndicator(
                    onRefresh: () async {
                      await Future.wait([
                        ref
                            .read(loginMethodsControllerProvider.notifier)
                            .loadLoginMethods(isRefresh: true),
                        _loadDeviceSecurity(),
                      ]);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 24),

                              if (state is LoginMethodsLoading) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: CircularProgressIndicator(
                                    color: context.themed(
                                      const Color(0xFF1E4ED8),
                                      AppDarkColors.primaryForeground,
                                    ),
                                  ),
                                ),
                              ] else if (state is LoginMethodsError) ...[
                                _buildErrorCard(state.message),
                                const SizedBox(height: 16),
                              ],

                              // Method 1: WhatsApp
                              _buildMethodCard(
                                iconPath: _svgWhatsApp,
                                iconWidth: 20,
                                iconHeight: 20,
                                title: 'WhatsApp',
                                subtitle: state is LoginMethodsLoaded
                                    ? (state.methods.phone.isNotEmpty
                                          ? state.methods.phone
                                          : 'Not configured')
                                    : (state is LoginMethodsLoading
                                          ? 'Loading...'
                                          : 'Not configured'),
                                accentColor: hasPhone
                                    ? successColor
                                    : mutedColor,
                                badgeText: hasPhone ? 'Configured' : 'Not Set',
                                badgeTextColor: hasPhone
                                    ? successColor
                                    : mutedColor,
                                badgeBgColor: hasPhone ? successBg : mutedBg,
                                badgeBorderColor: hasPhone
                                    ? successBorder
                                    : mutedBorder,
                              ),

                              const SizedBox(height: 12),

                              // Method 2: Email
                              _buildMethodCard(
                                iconPath: _svgEmail,
                                iconWidth: 20,
                                iconHeight: 16,
                                title: 'Email',
                                subtitle: state is LoginMethodsLoaded
                                    ? (state.methods.email.isNotEmpty
                                          ? state.methods.email
                                          : 'Not configured')
                                    : (state is LoginMethodsLoading
                                          ? 'Loading...'
                                          : 'Not configured'),
                                accentColor: hasEmail
                                    ? successColor
                                    : mutedColor,
                                badgeText: hasEmail ? 'Configured' : 'Not Set',
                                badgeTextColor: hasEmail
                                    ? successColor
                                    : mutedColor,
                                badgeBgColor: hasEmail ? successBg : mutedBg,
                                badgeBorderColor: hasEmail
                                    ? successBorder
                                    : mutedBorder,
                              ),

                              const SizedBox(height: 12),

                              // Method 3: Account Password (from backend security.hasPassword)
                              if (state is LoginMethodsLoaded) ...[
                                _buildMethodCard(
                                  iconPath: _svgLock,
                                  iconWidth: 16,
                                  iconHeight: 20,
                                  title: 'Password',
                                  subtitle: hasPassword
                                      ? 'Password sign-in is enabled on your account'
                                      : 'No password set on this account',
                                  accentColor: hasPassword
                                      ? primaryColor
                                      : mutedColor,
                                  badgeText: hasPassword ? 'Set' : 'Not Set',
                                  badgeTextColor: hasPassword
                                      ? primaryColor
                                      : mutedColor,
                                  badgeBgColor: hasPassword
                                      ? primaryBg
                                      : mutedBg,
                                  badgeBorderColor: hasPassword
                                      ? primaryBorder
                                      : mutedBorder,
                                ),
                                const SizedBox(height: 12),
                              ],

                              // Method 4: Device PIN / Screen Lock (dynamic, interactive)
                              _buildMethodCard(
                                iconPath: _svgLock,
                                iconWidth: 16,
                                iconHeight: 20,
                                title: 'PIN',
                                subtitle: pinSubtitle,
                                accentColor: _deviceLockEnabled
                                    ? successColor
                                    : (pinAvailable
                                          ? primaryColor
                                          : mutedColor),
                                badgeText: _deviceAuthBusy && !bioAvailable
                                    ? 'Checking'
                                    : pinBadge,
                                badgeTextColor: _deviceLockEnabled
                                    ? successColor
                                    : (pinAvailable
                                          ? primaryColor
                                          : mutedColor),
                                badgeBgColor: _deviceLockEnabled
                                    ? successBg
                                    : (pinAvailable ? primaryBg : mutedBg),
                                badgeBorderColor: _deviceLockEnabled
                                    ? successBorder
                                    : (pinAvailable
                                          ? primaryBorder
                                          : mutedBorder),
                                onTap: _handleDeviceLockTap,
                              ),

                              const SizedBox(height: 12),

                              // Method 5: Biometrics (dynamic, interactive when hardware exists)
                              _buildMethodCard(
                                iconPath: _svgBiometric,
                                iconWidth: 18,
                                iconHeight: 20,
                                title: 'Biometrics',
                                subtitle: bioSubtitle,
                                accentColor: _deviceLockEnabled && bioAvailable
                                    ? successColor
                                    : (bioAvailable
                                          ? primaryColor
                                          : mutedColor),
                                badgeText: _deviceAuthBusy && bioAvailable
                                    ? 'Checking'
                                    : bioBadge,
                                badgeTextColor:
                                    _deviceLockEnabled && bioAvailable
                                    ? successColor
                                    : (bioAvailable
                                          ? primaryColor
                                          : mutedColor),
                                badgeBgColor: _deviceLockEnabled && bioAvailable
                                    ? successBg
                                    : (bioAvailable ? primaryBg : mutedBg),
                                badgeBorderColor:
                                    _deviceLockEnabled && bioAvailable
                                    ? successBorder
                                    : (bioAvailable
                                          ? primaryBorder
                                          : mutedBorder),
                                onTap: bioAvailable
                                    ? _handleDeviceLockTap
                                    : null,
                              ),

                              const SizedBox(height: 32),

                              _buildFooterNote(),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.themed(const Color(0xFFFEF2F2), AppDarkColors.errorBg),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.themed(
            const Color(0xFFFCA5A5),
            AppDarkColors.error.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: context.themed(
                  const Color(0xFFDC2626),
                  AppDarkColors.error,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Failed to load login methods',
                  style: GoogleFonts.hankenGrotesk(
                    fontWeight: FontWeight.w600,
                    color: context.themed(
                      const Color(0xFF991B1B),
                      AppDarkColors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 12,
              color: context.themed(
                const Color(0xFFB91C1C),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => ref
                .read(loginMethodsControllerProvider.notifier)
                .loadLoginMethods(),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.themed(
                const Color(0xFFDC2626),
                AppDarkColors.error,
              ),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Container(
      height: 59,
      padding: const EdgeInsets.only(left: 16, right: 56),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(9999),
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutePaths.parentSecurityPrivacy);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: context.themed(
                  const Color(0xFF191C1E),
                  AppDarkColors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                AppStrings.tr(
                  'login_methods',
                  ref.watch(appLocaleProvider).languageCode,
                ),
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 25.5,
                  fontWeight: FontWeight.w700,
                  height: 32 / 24,
                  color: context.themed(
                    const Color(0xFF191C1E),
                    AppDarkColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodCard({
    required String iconPath,
    required double iconWidth,
    required double iconHeight,
    required String title,
    required String subtitle,
    required Color accentColor,
    required String badgeText,
    required Color badgeTextColor,
    required Color badgeBgColor,
    required Color badgeBorderColor,
    VoidCallback? onTap,
  }) {
    final card = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themed(const Color(0xFFFAF8FF), AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: accentColor.withValues(alpha: 0.8), width: 4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: context.themedColors(
                  const [Color(0xFFFFFFFF), Color(0xFFE6E6E6)],
                  const [
                    AppDarkColors.surfaceElevated,
                    AppDarkColors.surfaceSecondary,
                  ],
                ),
              ),
              boxShadow: context.isDarkMode
                  ? const [
                      BoxShadow(
                        color: Color(0x33000000),
                        offset: Offset(4, 4),
                        blurRadius: 10,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Color(0xFFD9D9D9),
                        offset: Offset(4, 4),
                        blurRadius: 10,
                      ),
                      BoxShadow(
                        color: Colors.white,
                        offset: Offset(-4, -4),
                        blurRadius: 10,
                      ),
                    ],
            ),
            child: Center(
              child: SvgPicture.asset(
                iconPath,
                width: iconWidth,
                height: iconHeight,
                colorFilter: ColorFilter.mode(accentColor, BlendMode.srcIn),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 24 / 16,
                    color: context.themed(
                      const Color(0xFF1A1B23),
                      AppDarkColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14,
                    color: context.themed(
                      const Color(0xFF434655),
                      AppDarkColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: badgeBgColor,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: badgeBorderColor, width: 1),
            ),
            child: Text(
              badgeText,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 16 / 12,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: card,
    );
  }

  Widget _buildFooterNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          _svgLock,
          width: 12,
          height: 15.75,
          colorFilter: ColorFilter.mode(
            context.themed(const Color(0xFF747686), AppDarkColors.textMuted),
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'TrueLern uses secure account verification and optional biometric login with your device security method.',
            textAlign: TextAlign.center,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 20 / 14,
              color: context.themed(
                const Color(0xFF747686),
                AppDarkColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
