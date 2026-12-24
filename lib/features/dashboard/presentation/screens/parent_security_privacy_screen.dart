import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/services/device_auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/parent_hamburger_drawer.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';

/// Parent Security & Privacy Screen — PURE FRONTEND ONLY.
///
/// Figma Source of Truth: `Parent(full app)_TreLern`, Frame: `Security & Privacy` (Node 104:314).
/// Displays the exact Figma design:
/// - Header with Back button and Title "Security & Privacy"
/// - Gradient background (Lavender -> Sky Blue -> White)
/// - SECURITY Section:
///   - Login Methods (WhatsApp, Email, PIN, Biometric)
///   - Biometric Login (Fingerprint or Face ID + Toggle switch)
///   - Login & Devices (Manage active sessions)
///   - Recent Security Activity (View login history)
/// - PRIVACY Section:
///   - Personal Information (Name, Email, WhatsApp)
///   - Privacy Preferences (Data sharing & visibility)
///   - Communication Preferences (Notifications & alerts)
///   - Data & Privacy (Download data or delete account)
/// - Legal Documents Group:
///   - Privacy Policy
///   - Terms & Conditions
///
/// STRICT RULES:
/// - Zero backend calls / Zero API calls / Pure static frontend
/// - No bottom navigation bar (matching Figma Node 104:314)
class ParentSecurityPrivacyScreen extends ConsumerStatefulWidget {
  const ParentSecurityPrivacyScreen({super.key});

  @override
  ConsumerState<ParentSecurityPrivacyScreen> createState() =>
      _ParentSecurityPrivacyScreenState();
}

class _ParentSecurityPrivacyScreenState
    extends ConsumerState<ParentSecurityPrivacyScreen> {
  bool _biometricEnabled = false;
  bool _biometricBusy = false;
  bool _deviceSecure = false;
  String _biometricTitle = 'Biometric Login';
  String _biometricSubtitle = 'Checking device security...';

  // Icon assets downloaded directly from Figma MCP asset server
  static const _svgChevronRight = 'assets/icons/sec_chevron_right.svg';
  static const _svgLoginMethods = 'assets/icons/sec_login_methods.svg';
  static const _svgBiometric = 'assets/icons/sec_biometric.svg';
  static const _svgLoginDevices = 'assets/icons/sec_login_devices.svg';
  static const _svgSecurityActivity = 'assets/icons/sec_security_activity.svg';
  static const _svgPersonalInfo = 'assets/icons/sec_personal_info.svg';
  static const _svgPrivacyPref = 'assets/icons/sec_privacy_pref.svg';
  static const _svgCommPref = 'assets/icons/sec_comm_pref.svg';
  static const _svgDataPrivacy = 'assets/icons/sec_data_privacy.svg';
  static const _svgPrivacyPolicy = 'assets/icons/sec_privacy_policy.svg';
  static const _svgTerms = 'assets/icons/sec_terms.svg';

  @override
  void initState() {
    super.initState();
    _loadBiometricPreference();
  }

  Future<void> _loadBiometricPreference() async {
    final prefs = ref.read(deviceLockPreferenceStoreProvider);
    final deviceAuth = ref.read(deviceAuthServiceProvider);
    final enabled = await prefs.isEnabled();
    final capability = await deviceAuth.getCapability();
    if (!mounted) return;
    setState(() {
      _deviceSecure = capability.isDeviceSecure;
      _biometricEnabled = enabled && capability.isDeviceSecure;
      // Keep one familiar feature name on every device. The subtitle explains
      // whether this device will use Face Unlock, iris/fingerprint, or its
      // PIN, pattern, or password fallback.
      _biometricTitle = 'Biometric Login';
      _biometricSubtitle = capability.subtitle;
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

  Future<void> _toggleBiometric() async {
    if (_biometricBusy) return;
    final prefs = ref.read(deviceLockPreferenceStoreProvider);
    final deviceAuth = ref.read(deviceAuthServiceProvider);

    if (_biometricEnabled) {
      await prefs.setEnabled(false);
      if (mounted) {
        setState(() => _biometricEnabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometric login disabled.')),
        );
      }
      return;
    }

    setState(() => _biometricBusy = true);
    try {
      final result = await deviceAuth.authenticate(
        title: 'Enable TrueLern Lock',
        reason: 'Confirm your biometrics or device screen lock to enable quick unlock',
      );
      if (!mounted) return;

      if (result.isSuccess) {
        await prefs.setEnabled(true);
        if (!mounted) return;
        setState(() {
          _deviceSecure = true;
          _biometricEnabled = true;
        });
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
      if (mounted) setState(() => _biometricBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('parent_security_privacy_screen'),
      drawer: const ParentHamburgerDrawer(),
      body: Builder(
        builder: (scaffoldContext) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            final scaffoldState = Scaffold.maybeOf(scaffoldContext);
            if (scaffoldState?.isDrawerOpen ?? false) {
              scaffoldState!.closeDrawer();
              return;
            }
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutePaths.parentDashboard);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: context.themedColors(const [
                  Color(0xFFF3E8FF), // rgb(243, 232, 255)
                  Color(0xFFE0F2FE), // rgb(224, 242, 254)
                  Color(0xFFFFFFFF), // rgb(255, 255, 255)
                ], AppDarkColors.canvasGradient),
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header - Top Navigation (Node 104:315)
                  _buildTopHeader(context),

                  // Main Content ScrollView (Node 104:322)
                  Expanded(
                    child: AppRefreshIndicator(
                      onRefresh: _loadBiometricPreference,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 24,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 600),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ── SECURITY SECTION (Node 104:323) ──
                                _buildSectionTitle(AppStrings.tr('security', ref.watch(appLocaleProvider).languageCode)),
                                const SizedBox(height: 12),
                                _buildCardGroup([
                                  _buildSettingRow(
                                    iconPath: _svgLoginMethods,
                                    title: AppStrings.tr('login_methods', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'WhatsApp, Email, PIN, Biometric',
                                    showDivider: true,
                                    onTap: () async {
                                      await context.push(
                                        AppRoutePaths.parentLoginMethods,
                                      );
                                      if (mounted) {
                                        await _loadBiometricPreference();
                                      }
                                    },
                                  ),
                                  _buildBiometricRow(),
                                  _buildSettingRow(
                                    iconPath: _svgLoginDevices,
                                    title: AppStrings.tr('login_devices', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'Manage active sessions',
                                    showDivider: true,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentLoginDevices,
                                      );
                                    },
                                  ),
                                  _buildSettingRow(
                                    iconPath: _svgSecurityActivity,
                                    title: AppStrings.tr('recent_security_activity', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'View login history',
                                    showDivider: false,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths
                                            .parentRecentSecurityActivity,
                                      );
                                    },
                                  ),
                                ]),

                                const SizedBox(height: 24),

                                // ── PRIVACY SECTION (Node 104:388) ──
                                _buildSectionTitle(AppStrings.tr('privacy', ref.watch(appLocaleProvider).languageCode)),
                                const SizedBox(height: 12),
                                _buildCardGroup([
                                  _buildSettingRow(
                                    iconPath: _svgPersonalInfo,
                                    title: AppStrings.tr('personal_information', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'Name, Email, WhatsApp',
                                    showDivider: true,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentPersonalInfo,
                                      );
                                    },
                                  ),
                                  _buildSettingRow(
                                    iconPath: _svgPrivacyPref,
                                    title: AppStrings.tr('privacy_preferences', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'Data sharing & visibility',
                                    showDivider: true,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentPrivacyPreferences,
                                      );
                                    },
                                  ),
                                  _buildSettingRow(
                                    iconPath: _svgCommPref,
                                    title: AppStrings.tr('communication_preferences', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'Notifications & alerts',
                                    showDivider: true,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths
                                            .parentCommunicationPreferences,
                                      );
                                    },
                                  ),
                                  _buildSettingRow(
                                    iconPath: _svgDataPrivacy,
                                    title: AppStrings.tr('data_privacy', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: 'Download data or delete account',
                                    showDivider: false,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentDataPrivacy,
                                      );
                                    },
                                  ),
                                ]),

                                const SizedBox(height: 8),

                                // ── Legal Documents Group (Node 104:441) ──
                                _buildCardGroup([
                                  _buildSettingRow(
                                    iconPath: _svgPrivacyPolicy,
                                    title: AppStrings.tr('privacy_policy', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: null,
                                    showDivider: true,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentPrivacyPolicy,
                                      );
                                    },
                                  ),
                                  _buildSettingRow(
                                    iconPath: _svgTerms,
                                    title: AppStrings.tr('terms_conditions', ref.watch(appLocaleProvider).languageCode),
                                    subtitle: null,
                                    showDivider: false,
                                    onTap: () {
                                      context.push(
                                        AppRoutePaths.parentTermsConditions,
                                      );
                                    },
                                  ),
                                ]),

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
      ),
    );
  }

  /// Header Top Navigation matching transparent Home Screen AppBar geometry
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      height: 59,
      padding: const EdgeInsets.only(left: 16, right: 40),
      child: Row(
        children: [
          // Back button (Node 104:316)
          InkWell(
            borderRadius: BorderRadius.circular(9999),
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutePaths.parentDashboard);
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

          // Centered Title (Node 104:320 / 104:321)
          Expanded(
            child: Center(
              child: Text(
                AppStrings.tr('security_privacy', ref.watch(appLocaleProvider).languageCode),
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

  /// Section Title matching Figma Nodes 104:325 & 104:390
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 24 / 16,
          letterSpacing: 0.8,
          color: context.themed(
            const Color(0xFF434655),
            AppDarkColors.textMuted,
          ),
        ),
      ),
    );
  }

  /// White rounded card grouping matching Figma Nodes 104:326, 104:391, 104:441
  Widget _buildCardGroup(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12),
        border: context.isDarkMode
            ? Border.all(color: AppDarkColors.border)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(children: children),
      ),
    );
  }

  /// Standard setting row with icon, title, subtitle, divider, chevron
  Widget _buildSettingRow({
    required String iconPath,
    required String title,
    required String? subtitle,
    required bool showDivider,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: context.themed(
                      const Color(0xFFE2E1ED),
                      AppDarkColors.border,
                    ),
                    width: 1,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            // Icon in rounded square background (Node 104:329)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.themed(
                  const Color(0xFFEDEDF9),
                  AppDarkColors.primaryTonal,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: SvgPicture.asset(
                  iconPath,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    context.themed(
                      const Color(0xFF0037B1),
                      AppDarkColors.primaryForeground,
                    ),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Title & optional Subtitle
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
                  if (subtitle != null) ...[
                    Text(
                      subtitle,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 20 / 14,
                        color: context.themed(
                          const Color(0xFF747686),
                          AppDarkColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Chevron Right (Node 104:337)
            SvgPicture.asset(
              _svgChevronRight,
              width: 7.4,
              height: 12,
              colorFilter: ColorFilter.mode(
                context.themed(
                  const Color(0xFF747686),
                  AppDarkColors.textMuted,
                ),
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Biometric Login Row with custom Switch matching Figma Nodes 104:351 - 104:363
  Widget _buildBiometricRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: context.themed(
              const Color(0xFFE2E1ED),
              AppDarkColors.border,
            ),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Biometric Fingerprint Icon (Node 104:353)
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFEDEDF9),
                AppDarkColors.primaryTonal,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: SvgPicture.asset(
                _svgBiometric,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  context.themed(
                    const Color(0xFF0037B1),
                    AppDarkColors.primaryForeground,
                  ),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Title & Subtitle (Node 104:357 - 104:360)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _biometricTitle == 'Biometric Login' ? AppStrings.tr('biometric_login', ref.watch(appLocaleProvider).languageCode) : (_biometricTitle == 'Device Lock Login' ? AppStrings.tr('device_lock_login', ref.watch(appLocaleProvider).languageCode) : _biometricTitle),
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
                  _deviceSecure
                      ? '$_biometricSubtitle${_biometricEnabled ? ' · On' : ''}'
                      : _biometricSubtitle,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14,
                    color: context.themed(
                      const Color(0xFF747686),
                      AppDarkColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_biometricBusy)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          else
            // Switch toggle matching Figma Node 104:361 (44x24 pill)
            GestureDetector(
              onTap: _toggleBiometric,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 24,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9999),
                  color: _biometricEnabled
                      ? context.themed(
                          const Color(0xFF1E4ED8),
                          AppDarkColors.primary,
                        )
                      : context.themed(
                          const Color(0xFFC4C5D7),
                          AppDarkColors.borderMedium,
                        ),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: _biometricEnabled
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
