import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/controllers/auth_state.dart';
import '../controllers/parent_profile_controller.dart';
import '../controllers/parent_profile_state.dart';
import '../controllers/notification_preferences_controller.dart';
import '../controllers/parent_preferences_controller.dart';
import '../controllers/parent_preferences_state.dart';
import '../controllers/notification_preferences_state.dart';
import '../widgets/parent_hamburger_drawer.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';

/// Parent Account Settings Screen.
///
/// Figma Source of Truth: `Parent(full app)_TreLern`
/// Frame Name: `Account Settings` (Node `76:1485`, 390xAuto)
///
/// Profile and identity data dynamically loaded from:
/// `GET /api/parent/profile` via [parentProfileControllerProvider].
class ParentAccountSettingsScreen extends ConsumerStatefulWidget {
  const ParentAccountSettingsScreen({super.key});

  @override
  ConsumerState<ParentAccountSettingsScreen> createState() =>
      _ParentAccountSettingsScreenState();
}

class _ParentAccountSettingsScreenState
    extends ConsumerState<ParentAccountSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(parentProfileControllerProvider.notifier).loadProfile();
      ref
          .read(notificationPreferencesControllerProvider.notifier)
          .loadPreferences();
      ref.read(parentPreferencesControllerProvider.notifier).loadPreferences();
    });
  }

  // Assets extracted directly from Figma Node 76:1485
  static const _avatarImg = 'assets/images/account_avatar.png';
  static const _svgEditPencil = 'assets/icons/account_edit_pencil.svg';
  static const _svgNameUser = 'assets/icons/account_name_user.svg';
  static const _svgChevronRight = 'assets/icons/account_chevron_right.svg';
  static const _svgEmail = 'assets/icons/account_email.svg';
  static const _svgWhatsapp = 'assets/icons/account_whatsapp.svg';
  static const _svgNotifications = 'assets/icons/account_notifications.svg';
  static const _svgLanguage = 'assets/icons/account_language.svg';
  static const _svgTimezone = 'assets/icons/account_timezone.svg';
  static const _svgLoginMethods = 'assets/icons/account_login_methods.svg';
  static const _svgPrivacy = 'assets/icons/account_privacy.svg';
  static const _svgSignOut = 'assets/icons/account_sign_out.svg';
  static const _svgDelete = 'assets/icons/account_delete.svg';

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(parentProfileControllerProvider);
    final authState = ref.watch(authControllerProvider);

    final String displayName;
    final String displayEmail;
    final String displayPhone;
    if (profileState is ParentProfileLoaded) {
      displayName = profileState.profile.fullName;
      displayEmail = profileState.profile.email;
      displayPhone = profileState.profile.phone.isNotEmpty
          ? profileState.profile.phone
          : (profileState.profile.alternatePhone.isNotEmpty
                ? profileState.profile.alternatePhone
                : 'Not provided');
    } else if (authState is Authenticated && authState.user != null) {
      displayName =
          (authState.user!.name != null && authState.user!.name!.isNotEmpty)
          ? authState.user!.name!
          : 'Parent';
      displayEmail = authState.user!.email ?? '';
      displayPhone = 'Not provided';
    } else {
      displayName = 'Parent';
      displayEmail = '';
      displayPhone = 'Not provided';
    }

    return Scaffold(
      key: const Key('parent_account_settings_screen'),
      backgroundColor: context.themed(Colors.white, AppDarkColors.background),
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
                begin: const Alignment(-0.8, -0.8),
                end: const Alignment(0.8, 0.8),
                colors: context.themedColors(const [
                  Color(0xFFF3E8FF), // rgb(243, 232, 255) - lavender
                  Color(0xFFE0F2FE), // rgb(224, 242, 254) - light sky blue
                  Color(0xFFFFFFFF), // rgb(255, 255, 255) - white
                ], AppDarkColors.canvasGradient),
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // ── Top App Bar (Node 76:1486) ─────────────────────────
                  _buildTopAppBar(context),

                  // ── Scrollable Body ─────────────────────────────────────
                  Expanded(
                    child: AppRefreshIndicator(
                      onRefresh: () async {
                        await ref
                            .read(parentProfileControllerProvider.notifier)
                            .loadProfile(refresh: true);
                      },
                      child: SingleChildScrollView(
                        key: const Key('account_settings_scroll_view'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 48),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 896),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ── Profile Header (Node 76:1493) ───────────────
                                _buildProfileHeader(
                                  context,
                                  name: displayName,
                                  avatarUrl: profileState is ParentProfileLoaded
                                      ? _resolveAvatarUrl(
                                          profileState.profile.avatar,
                                        )
                                      : null,
                                  isUploading:
                                      profileState is ParentProfileLoaded &&
                                      profileState.isUpdating,
                                ),

                                const SizedBox(height: 24),

                                // ── PERSONAL Section (Node 76:1505) ──────────────
                                _buildSectionHeader(
                                  AppStrings.tr(
                                    'personal',
                                    ref.watch(appLocaleProvider).languageCode,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildPersonalCard(
                                  context,
                                  name: displayName,
                                  email: displayEmail,
                                  phone: displayPhone,
                                ),

                                const SizedBox(height: 24),

                                // ── PREFERENCES Section (Node 76:1545) ───────────
                                _buildSectionHeader(
                                  AppStrings.tr(
                                    'preferences',
                                    ref.watch(appLocaleProvider).languageCode,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildPreferencesCard(),

                                const SizedBox(height: 24),

                                // ── SECURITY Section (Node 76:1583) ──────────────
                                _buildSectionHeader(
                                  AppStrings.tr(
                                    'security',
                                    ref.watch(appLocaleProvider).languageCode,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildSecurityCard(context),

                                const SizedBox(height: 24),

                                // ── ACCOUNT Section (Node 76:1599) ───────────────
                                _buildSectionHeader(
                                  AppStrings.tr(
                                    'account',
                                    ref.watch(appLocaleProvider).languageCode,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _buildAccountCard(context),

                                const SizedBox(height: 12),

                                // ── Destructive Actions (Node 76:1612) ───────────
                                _buildDestructiveActions(context),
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

  /// Top App Bar matching transparent Home Screen AppBar geometry
  Widget _buildTopAppBar(BuildContext context) {
    return SizedBox(
      height: 59,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Centered Title (Node 76:1490/76:1491)
          Center(
            child: Text(
              AppStrings.tr(
                'account_settings',
                ref.watch(appLocaleProvider).languageCode,
              ),
              style: GoogleFonts.hankenGrotesk(
                fontSize: 25.5,
                fontWeight: FontWeight.w700,
                color: context.themed(
                  const Color(0xFF191C1E),
                  AppDarkColors.textPrimary,
                ),
                height: 32 / 24,
              ),
            ),
          ),

          // Left Back Button (Node 76:1487/76:1488)
          Positioned(
            left: 16,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('account_settings_back_button'),
                borderRadius: BorderRadius.circular(9999),
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutePaths.parentDashboard);
                  }
                },
                child: Padding(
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
            ),
          ),
        ],
      ),
    );
  }

  /// Profile Header (Node 76:1493)
  /// Avatar 96x96 with border and edit pencil badge, authoritative name, "Parent Account" label.
  Widget _buildProfileHeader(
    BuildContext context, {
    required String name,
    String? avatarUrl,
    bool isUploading = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar with Edit Badge (Node 76:1498)
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Avatar Image Container (Node 76:1500)
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _handleAvatarEdit(context),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.themed(
                        const Color(0xFFFAF8FF),
                        AppDarkColors.surfaceElevated,
                      ),
                      width: 4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 15,
                        offset: Offset(0, 10),
                        spreadRadius: -3,
                      ),
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 6,
                        offset: Offset(0, 4),
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (avatarUrl != null && avatarUrl.isNotEmpty)
                          Image.network(
                            avatarUrl,
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Image.asset(
                                  _avatarImg,
                                  width: 96,
                                  height: 96,
                                  fit: BoxFit.cover,
                                ),
                          )
                        else
                          Image.asset(
                            _avatarImg,
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                          ),
                        if (isUploading)
                          Container(
                            color: Colors.black.withValues(alpha: 0.45),
                            alignment: Alignment.center,
                            child: const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Edit Pencil Button (Node 76:1501)
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _handleAvatarEdit(context),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.themed(
                        const Color(0xFF0037B1),
                        AppDarkColors.primary,
                      ), // Primary brand blue
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 6,
                          offset: Offset(0, 4),
                          spreadRadius: -1,
                        ),
                        BoxShadow(
                          color: Color(0x1A000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                          spreadRadius: -2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _svgEditPencil,
                        width: 13.5,
                        height: 13.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Name (Node 76:1494/76:1495)
          Text(
            name,
            key: const Key('account_settings_parent_name'),
            style: GoogleFonts.hankenGrotesk(
              fontSize: 21.5,
              fontWeight: FontWeight.w600,
              color: context.themed(
                const Color(0xFF1A1B23),
                AppDarkColors.textPrimary,
              ),
              height: 28 / 20,
            ),
          ),

          const SizedBox(height: 4),

          // Label "Parent Account" (Node 76:1496/76:1497)
          Text(
            'Parent Account',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: context.themed(
                const Color(0xFF434655),
                AppDarkColors.textSecondary,
              ),
              height: 20 / 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Section Header (Node 76:1506, 76:1546, 76:1584, 76:1600)
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: context.themed(
            const Color(0xFF434655),
            AppDarkColors.textMuted,
          ),
          letterSpacing: 0.7,
          height: 20 / 14,
        ),
      ),
    );
  }

  /// PERSONAL Section Card (Node 76:1508)
  /// Name, Email, WhatsApp rows.
  Widget _buildPersonalCard(
    BuildContext context, {
    required String name,
    required String email,
    required String phone,
  }) {
    return _buildCardContainer(
      children: [
        // Name Row (Node 76:1509)
        _buildSettingsRow(
          iconBg: context.themed(
            const Color(0x33DCE1FF),
            AppDarkColors.primaryTonal,
          ),
          iconSvg: _svgNameUser,
          iconWidth: 16,
          iconHeight: 16,
          iconDarkTint: AppDarkColors.primaryForeground,
          label: AppStrings.tr(
            'name',
            ref.watch(appLocaleProvider).languageCode,
          ),
          value: name,
          showChevron: true,
          showDivider: true,
          onTap: () => context.push(AppRoutePaths.parentPersonalInfo),
        ),

        // Email Row (Node 76:1521)
        _buildSettingsRow(
          iconBg: context.themed(
            const Color(0x33DCE1FF),
            AppDarkColors.primaryTonal,
          ),
          iconSvg: _svgEmail,
          iconWidth: 20,
          iconHeight: 16,
          iconDarkTint: AppDarkColors.primaryForeground,
          label: AppStrings.tr(
            'email',
            ref.watch(appLocaleProvider).languageCode,
          ),
          value: email.isNotEmpty ? email : 'Not set',
          showChevron: true,
          showDivider: true,
          onTap: () => context.push(AppRoutePaths.parentPersonalInfo),
        ),

        // WhatsApp Row (Node 76:1533)
        _buildSettingsRow(
          iconBg: context.themed(
            const Color(0x3322D3EE),
            const Color(0x2622D3EE),
          ),
          iconSvg: _svgWhatsapp,
          iconWidth: 15,
          iconHeight: 22,
          label: AppStrings.tr(
            'whatsapp',
            ref.watch(appLocaleProvider).languageCode,
          ),
          value: phone,
          showChevron: true,
          showDivider: false,
          onTap: () => context.push(AppRoutePaths.parentPersonalInfo),
        ),
      ],
    );
  }

  /// PREFERENCES Section Card (Node 76:1548)
  /// Notifications (toggle), Language, Timezone.
  Widget _buildPreferencesCard() {
    final preferencesState = ref.watch(
      notificationPreferencesControllerProvider,
    );
    final notificationsEnabled =
        preferencesState is NotificationPreferencesLoaded
        ? preferencesState.preferences.pushEnabled
        : false;
    return _buildCardContainer(
      children: [
        // Notifications Row (Node 76:1549)
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (preferencesState is NotificationPreferencesLoaded) {
                ref
                    .read(notificationPreferencesControllerProvider.notifier)
                    .updateChannelPreference(push: !notificationsEnabled);
              } else {
                ref
                    .read(notificationPreferencesControllerProvider.notifier)
                    .loadPreferences();
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  // Icon Box (Node 76:1551)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.themed(
                        const Color(0x338A4CFC),
                        const Color(0x268A4CFC),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _svgNotifications,
                        width: 16,
                        height: 20,
                        colorFilter: context.isDarkMode
                            ? const ColorFilter.mode(
                                Color(0xFFA78BFA),
                                BlendMode.srcIn,
                              )
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Title (Node 76:1555)
                  Expanded(
                    child: Text(
                      AppStrings.tr(
                        'notifications',
                        ref.watch(appLocaleProvider).languageCode,
                      ),
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.themed(
                          const Color(0xFF1A1B23),
                          AppDarkColors.textPrimary,
                        ),
                        height: 24 / 16,
                      ),
                    ),
                  ),

                  // Toggle Switch (Node 76:1556)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 24,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: notificationsEnabled
                          ? context.themed(
                              const Color(0xFF0037B1),
                              AppDarkColors.primary,
                            ) // Figma blue
                          : context.themed(
                              const Color(0xFFC4C5D7),
                              AppDarkColors.borderMedium,
                            ),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Align(
                      alignment: notificationsEnabled
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Divider(
          height: 1,
          thickness: 1,
          color: context.themed(const Color(0xFFE8E7F3), AppDarkColors.border),
        ),

        // Language Row (Node 76:1559)
        _buildActionRow(
          iconBg: context.themed(
            const Color(0xFFE8E7F3),
            AppDarkColors.surfaceSecondary,
          ),
          iconSvg: _svgLanguage,
          iconWidth: 20,
          iconHeight: 20,
          iconDarkTint: AppDarkColors.textPrimary,
          title: AppStrings.tr(
            'language',
            ref.watch(appLocaleProvider).languageCode,
          ),
          trailingText: _resolvedLanguage(ref),
          showDivider: true,
          onTap: () => _showLanguagePicker(context),
        ),

        // Timezone Row (Node 76:1571)
        _buildActionRow(
          iconBg: context.themed(
            const Color(0x334F46E5),
            AppDarkColors.primaryTonal,
          ),
          iconSvg: _svgTimezone,
          iconWidth: 20,
          iconHeight: 20,
          iconDarkTint: AppDarkColors.primaryForeground,
          title: AppStrings.tr(
            'timezone',
            ref.watch(appLocaleProvider).languageCode,
          ),
          trailingText: _resolvedTimezone(ref),
          showDivider: true,
          onTap: () => _showTimezonePicker(context),
        ),

        _buildActionRow(
          iconBg: context.themed(
            const Color(0xFFE8E7F3),
            AppDarkColors.surfaceSecondary,
          ),
          iconSvg: _svgLanguage,
          iconWidth: 20,
          iconHeight: 20,
          iconDarkTint: AppDarkColors.textPrimary,
          title: AppStrings.tr(
            'app_theme',
            ref.watch(appLocaleProvider).languageCode,
          ),
          trailingText: switch (ref.watch(themeModeProvider)) {
            ThemeMode.dark => 'Dark',
            ThemeMode.light => 'Light',
            _ => 'System',
          },
          showDivider: false,
          onTap: () => _showThemePicker(context),
        ),
      ],
    );
  }

  /// SECURITY Section Card (Node 76:1586)
  Widget _buildSecurityCard(BuildContext context) {
    return _buildCardContainer(
      children: [
        _buildSettingsRow(
          iconBg: context.themed(
            const Color(0xFFE8E7F3),
            AppDarkColors.surfaceSecondary,
          ),
          iconSvg: _svgLoginMethods,
          iconWidth: 23,
          iconHeight: 12,
          iconDarkTint: AppDarkColors.textPrimary,
          label: AppStrings.tr(
            'login_methods',
            ref.watch(appLocaleProvider).languageCode,
          ),
          value: 'WhatsApp, Email, Biometric Login',
          showChevron: true,
          showDivider: false,
          onTap: () => context.push(AppRoutePaths.parentLoginMethods),
        ),
      ],
    );
  }

  /// ACCOUNT Section Card (Node 76:1602)
  Widget _buildAccountCard(BuildContext context) {
    return _buildCardContainer(
      children: [
        _buildActionRow(
          iconBg: context.themed(
            const Color(0xFFE8E7F3),
            AppDarkColors.surfaceSecondary,
          ),
          iconSvg: _svgPrivacy,
          iconWidth: 16,
          iconHeight: 20,
          iconDarkTint: AppDarkColors.textPrimary,
          title: AppStrings.tr(
            'privacy_policy',
            ref.watch(appLocaleProvider).languageCode,
          ),
          showDivider: false,
          onTap: () => context.push(AppRoutePaths.parentPrivacyPolicy),
        ),
      ],
    );
  }

  /// Destructive Actions (Node 76:1612)
  /// "Sign Out" button (Node 76:1613) and "Delete Account" button (Node 76:1617)
  Widget _buildDestructiveActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          // Sign Out Button (Node 76:1613)
          Material(
            color: context.themed(Colors.white, AppDarkColors.surface),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const Key('account_settings_sign_out_button'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showSignOutDialog(context),
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.themed(
                      const Color(0xFFFFDAD6),
                      AppDarkColors.error.withValues(alpha: 0.4),
                    ),
                    width: 1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000), // 0px 1px 1px rgba(0,0,0,0.05)
                      blurRadius: 1,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      _svgSignOut,
                      width: 18,
                      height: 18,
                      colorFilter: context.isDarkMode
                          ? const ColorFilter.mode(
                              AppDarkColors.error,
                              BlendMode.srcIn,
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sign Out',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.themed(
                          const Color(0xFFBA1A1A),
                          AppDarkColors.error,
                        ),
                        height: 24 / 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Delete Account Button (Node 76:1617)
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const Key('account_settings_delete_account_button'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showDeleteAccountDialog(context),
              child: Container(
                width: double.infinity,
                height: 50,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      _svgDelete,
                      width: 16,
                      height: 18,
                      colorFilter: context.isDarkMode
                          ? ColorFilter.mode(
                              AppDarkColors.error.withValues(alpha: 0.85),
                              BlendMode.srcIn,
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Delete Account',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.themed(
                          const Color(0xB3BA1A1A), // rgba(186, 26, 26, 0.7)
                          AppDarkColors.error.withValues(alpha: 0.85),
                        ),
                        height: 24 / 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Card container matching Figma's glassmorphism style:
  /// rgba(255, 255, 255, 0.9), border rgba(255, 255, 255, 0.5), radius 16px, shadow 0px 4px 20px rgba(0,0,0,0.04).
  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.themed(
          const Color(0xE6FFFFFF), // rgba(255, 255, 255, 0.9)
          AppDarkColors.surfaceGlass,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themed(
            const Color(0x80FFFFFF), // rgba(255, 255, 255, 0.5)
            AppDarkColors.surfaceGlassBorder,
          ),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(children: children),
      ),
    );
  }

  /// Row with Label + Bold Value (Name, Email, WhatsApp, Login Methods)
  Widget _buildSettingsRow({
    required Color iconBg,
    required String iconSvg,
    required double iconWidth,
    required double iconHeight,
    Color? iconDarkTint,
    required String label,
    required String value,
    required bool showChevron,
    required bool showDivider,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  // Icon Box
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        iconSvg,
                        width: iconWidth,
                        height: iconHeight,
                        colorFilter: context.isDarkMode && iconDarkTint != null
                            ? ColorFilter.mode(iconDarkTint, BlendMode.srcIn)
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Label + Value
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: context.themed(
                              const Color(0xFF434655),
                              AppDarkColors.textSecondary,
                            ),
                            height: 20 / 14,
                          ),
                        ),
                        Text(
                          value,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: context.themed(
                              const Color(0xFF1A1B23),
                              AppDarkColors.textPrimary,
                            ),
                            height: 24 / 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Chevron Right (Node 76:1519)
                  if (showChevron)
                    SvgPicture.asset(
                      _svgChevronRight,
                      width: 7.4,
                      height: 12,
                      colorFilter: context.isDarkMode
                          ? const ColorFilter.mode(
                              AppDarkColors.textMuted,
                              BlendMode.srcIn,
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: context.themed(
              const Color(0xFFE8E7F3),
              AppDarkColors.border,
            ),
          ),
      ],
    );
  }

  /// Single-line action row (Language, Timezone, Privacy Policy)
  Widget _buildActionRow({
    required Color iconBg,
    required String iconSvg,
    required double iconWidth,
    required double iconHeight,
    Color? iconDarkTint,
    required String title,
    String? trailingText,
    required bool showDivider,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  // Icon Box
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        iconSvg,
                        width: iconWidth,
                        height: iconHeight,
                        colorFilter: context.isDarkMode && iconDarkTint != null
                            ? ColorFilter.mode(iconDarkTint, BlendMode.srcIn)
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Title
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.themed(
                          const Color(0xFF1A1B23),
                          AppDarkColors.textPrimary,
                        ),
                        height: 24 / 16,
                      ),
                    ),
                  ),

                  // Trailing text if present
                  if (trailingText != null) ...[
                    Flexible(
                      child: Text(
                        trailingText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: context.themed(
                            const Color(0xFF434655),
                            AppDarkColors.textSecondary,
                          ),
                          height: 20 / 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Chevron Right
                  SvgPicture.asset(
                    _svgChevronRight,
                    width: 7.4,
                    height: 12,
                    colorFilter: context.isDarkMode
                        ? const ColorFilter.mode(
                            AppDarkColors.textMuted,
                            BlendMode.srcIn,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: context.themed(
              const Color(0xFFE8E7F3),
              AppDarkColors.border,
            ),
          ),
      ],
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Sign Out',
          style: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to sign out of your account?',
          style: GoogleFonts.hankenGrotesk(),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => _performSignOut(ctx),
            child: Text(
              'Sign Out',
              style: GoogleFonts.hankenGrotesk(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.hankenGrotesk(
                color: ctx.themed(
                  const Color(0xFF747686),
                  AppDarkColors.textMuted,
                ),
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      ),
    );
  }

  /// Executes the complete logout flow:
  /// 1. Dismisses dialog
  /// 2. Calls AuthController.logout() → clears tokens + sets Unauthenticated
  /// 3. Resets parent profile + children cached state
  /// 4. Navigates to /login (GoRouter redirect guard handles back-stack clearing)
  ///
  /// On failure: session is still cleared locally to prevent broken state.
  Future<void> _performSignOut(BuildContext dialogContext) async {
    // Dismiss confirmation dialog first
    if (dialogContext.mounted) Navigator.of(dialogContext).pop();

    try {
      // 1. Full session teardown: clears access/refresh tokens + activeChildId from secure storage
      //    and transitions AuthController state → Unauthenticated.
      await ref.read(authControllerProvider.notifier).logout();
    } catch (_) {
      // If logout API call fails (network error etc.), state is still set to
      // Unauthenticated inside AuthController.logout(), so we proceed safely.
    }

    // 2. Reset cached parent/child data so next login gets a clean state.
    ref.read(parentProfileControllerProvider.notifier).reset();

    // 3. Navigate to /login and clear the entire navigation stack.
    //    GoRouter's redirect guard (Unauthenticated → /login) also protects
    //    against Back returning to authenticated routes.
    if (mounted) {
      context.go(AppRoutePaths.login);
    }
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete Account',
          style: GoogleFonts.hankenGrotesk(
            fontWeight: FontWeight.w700,
            color: ctx.themed(const Color(0xFFBA1A1A), AppDarkColors.error),
          ),
        ),
        content: Text(
          'This action is irreversible. All your data and account information will be permanently removed.',
          style: GoogleFonts.hankenGrotesk(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.hankenGrotesk(
                color: ctx.themed(
                  const Color(0xFF747686),
                  AppDarkColors.textMuted,
                ),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(AppRoutePaths.parentDataPrivacy);
            },
            child: Text(
              'Delete',
              style: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _resolvedTimezone(WidgetRef ref) {
    final activeTz = ref.watch(appTimezoneProvider);
    final prefsState = ref.watch(parentPreferencesControllerProvider);
    final tzName =
        (prefsState is ParentPreferencesLoaded &&
            prefsState.preferences.timezone.trim().isNotEmpty)
        ? prefsState.preferences.timezone.trim()
        : activeTz;
    return '$tzName · ${formatTimeInAppTimezone(DateTime.now(), tzName)}';
  }

  String _resolvedLanguage(WidgetRef ref) {
    final activeCode = ref.watch(appLocaleProvider).languageCode;
    return const {
          'en': 'English',
          'hi': 'हिन्दी',
          'es': 'Español',
          'fr': 'Français',
          'ar': 'العربية',
        }[activeCode] ??
        'English';
  }

  Future<void> _showThemePicker(BuildContext context) async {
    final selected = await AppMotion.showSmoothBottomSheet<ThemeMode>(
      context: context,
      backgroundColor: context.appColors.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        final current = ref.read(themeModeProvider);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('App Theme'),
                subtitle: Text(
                  'Choose how TrueLern follows your device theme.',
                ),
              ),
              RadioGroup<ThemeMode>(
                groupValue: current,
                onChanged: (value) => Navigator.pop(sheetContext, value),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final option in const <(ThemeMode, String, String)>[
                      (ThemeMode.system, 'Default', 'Follow device settings'),
                      (ThemeMode.light, 'Light', 'Always use light theme'),
                      (ThemeMode.dark, 'Dark', 'Always use dark theme'),
                    ])
                      RadioListTile<ThemeMode>(
                        value: option.$1,
                        title: Text(option.$2),
                        subtitle: Text(option.$3),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted || selected == null) return;
    await ref.read(themeModeProvider.notifier).setThemeMode(selected);
  }

  String? _resolveAvatarUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final apiBaseUrl = ref.read(apiClientProvider).dio.options.baseUrl;
    final apiUri = Uri.tryParse(apiBaseUrl);
    if (apiUri == null || !apiUri.hasScheme) return null;
    final origin = '${apiUri.scheme}://${apiUri.authority}';
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$origin$normalizedPath';
  }

  Future<void> _handleAvatarEdit(BuildContext context) async {
    final action = await AppMotion.showSmoothBottomSheet<String>(
      context: context,
      backgroundColor: context.appColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Change Profile Photo'),
              subtitle: const Text('Pick an image from your device'),
              onTap: () => Navigator.pop(sheetContext, 'photo'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Personal Details'),
              subtitle: const Text('Update name, phone, and address'),
              onTap: () => Navigator.pop(sheetContext, 'profile'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'profile') {
      if (mounted) this.context.push(AppRoutePaths.parentPersonalInfo);
      return;
    }

    try {
      final files = await FilePicker.pickFiles(type: FileType.image);
      if (files.isEmpty) return;
      final file = files.first;
      final path = file.path;
      if (path == null || path.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(this.context).showSnackBar(
            const SnackBar(content: Text('Could not read the selected image.')),
          );
        }
        return;
      }
      final ok = await ref
          .read(parentProfileControllerProvider.notifier)
          .uploadAndSaveAvatar(filePath: path, fileName: file.name);
      if (!mounted) return;
      final profileState = ref.read(parentProfileControllerProvider);
      final msg = ok
          ? 'Profile photo updated.'
          : (profileState is ParentProfileLoaded
                ? (profileState.updateErrorMessage ??
                      'Failed to update profile photo.')
                : 'Failed to update profile photo.');
      ScaffoldMessenger.of(this.context)
          .showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(this.context)
          .showSnackBar(SnackBar(content: Text('Unable to select image: $e')));
    }
  }

  Future<void> _showLanguagePicker(BuildContext context) async {
    final prefsState = ref.read(parentPreferencesControllerProvider);
    final current = prefsState is ParentPreferencesLoaded
        ? prefsState.preferences.language.trim().toLowerCase()
        : 'en';
    final selected = await AppMotion.showSmoothBottomSheet<String>(
      context: context,
      backgroundColor: context.appColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Language'),
              subtitle: Text('Saved to your account preferences'),
            ),
            RadioGroup<String>(
              groupValue: current,
              onChanged: (value) => Navigator.pop(sheetContext, value),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in const <(String, String)>[
                    ('en', 'English (EN)'),
                    ('hi', 'Hindi (HI)'),
                    ('es', 'Spanish (ES)'),
                    ('fr', 'French (FR)'),
                    ('ar', 'Arabic (AR)'),
                  ])
                    RadioListTile<String>(
                      value: option.$1,
                      title: Text(option.$2),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    final ok = await ref
        .read(parentPreferencesControllerProvider.notifier)
        .updateLanguage(selected);
    if (!mounted) return;
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Language updated to ${selected.toUpperCase()}.'
              : 'Failed to update language.',
        ),
      ),
    );
  }

  Future<void> _showTimezonePicker(BuildContext context) async {
    final prefsState = ref.read(parentPreferencesControllerProvider);
    final current = prefsState is ParentPreferencesLoaded
        ? prefsState.preferences.timezone.trim()
        : 'UTC';
    const options = <(String, String)>[
      ('Asia/Kolkata', 'India (IST · UTC+5:30)'),
      ('UTC', 'Coordinated Universal Time (UTC)'),
      ('America/New_York', 'Eastern Time (US & Canada)'),
      ('America/Chicago', 'Central Time (US & Canada)'),
      ('America/Denver', 'Mountain Time (US & Canada)'),
      ('America/Los_Angeles', 'Pacific Time (US & Canada)'),
      ('America/Toronto', 'Toronto (Eastern Time)'),
      ('Europe/London', 'London (GMT / BST)'),
      ('Asia/Dubai', 'Dubai (GST · UTC+4)'),
      ('Asia/Singapore', 'Singapore (SGT · UTC+8)'),
      ('Australia/Sydney', 'Sydney (AEST / AEDT)'),
    ];
    final selected = await AppMotion.showSmoothBottomSheet<String>(
      context: context,
      backgroundColor: context.appColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Timezone'),
                subtitle: Text('Used for class reminders and schedules'),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: RadioGroup<String>(
                    groupValue: current,
                    onChanged: (value) => Navigator.pop(sheetContext, value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in options)
                          RadioListTile<String>(
                            value: option.$1,
                            title: Text(option.$1),
                            subtitle: Text(option.$2),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    final ok = await ref
        .read(parentPreferencesControllerProvider.notifier)
        .updateTimezone(selected);
    if (!mounted) return;
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Timezone updated to $selected.' : 'Failed to update timezone.',
        ),
      ),
    );
  }
}
