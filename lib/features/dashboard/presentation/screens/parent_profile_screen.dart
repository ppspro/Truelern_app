import 'package:flutter/cupertino.dart'
    show
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoTheme,
        CupertinoThemeData,
        showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart' show rootNavigatorKey;
import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/controllers/auth_state.dart';
import '../controllers/parent_profile_controller.dart';
import '../controllers/parent_profile_state.dart';
import '../controllers/children_controller.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';

/// Parent Profile Screen.
///
/// Figma Source of Truth: Parent(full app)_TreLern, Frame 76:1711.
///
/// Authoritative Parent identity dynamically loaded from:
/// `GET /api/parent/profile` via [parentProfileControllerProvider].
class ParentProfileScreen extends ConsumerStatefulWidget {
  const ParentProfileScreen({super.key});

  @override
  ConsumerState<ParentProfileScreen> createState() =>
      _ParentProfileScreenState();
}

class _ParentProfileScreenState extends ConsumerState<ParentProfileScreen> {
  // ── Menu items (Nodes 76:1742 → 76:1773) ────────────────────────────────
  static const _menuItems = [
    _MenuItem(label: 'My Profile', icon: Icons.person_outline_rounded),
    _MenuItem(label: 'My Child', icon: Icons.child_care_rounded),
    _MenuItem(label: 'Security & Privacy', icon: Icons.lock_outline_rounded),
    _MenuItem(label: 'Invoices', icon: Icons.receipt_long_outlined),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(parentProfileControllerProvider.notifier).loadProfile();
    });
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      ref
          .read(parentProfileControllerProvider.notifier)
          .loadProfile(refresh: true),
      ref
          .read(childrenControllerProvider.notifier)
          .loadChildren(isRefresh: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(parentProfileControllerProvider);
    final authState = ref.watch(authControllerProvider);

    final String displayName;
    final String displayEmail;
    if (profileState is ParentProfileLoaded) {
      displayName = profileState.profile.fullName;
      displayEmail = profileState.profile.email;
    } else if (authState is Authenticated && authState.user != null) {
      displayName =
          (authState.user!.name != null && authState.user!.name!.isNotEmpty)
          ? authState.user!.name!
          : 'Parent';
      displayEmail = authState.user!.email ?? '';
    } else {
      displayName = 'Parent';
      displayEmail = '';
    }

    return Scaffold(
      key: const Key('parent_profile_screen'),
      // No AppBar here — the shell screen suppresses its AppBar for this tab
      // and we build a custom one embedded in the body below.
      backgroundColor: context.themed(
        const Color(0xFFF5F7FA),
        AppDarkColors.background,
      ),
      body: AppRefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          key: const Key('profile_scroll_view'),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Hero Header Area (Node 76:1712) ──────────────────────────
              _buildHeroHeader(context, name: displayName, email: displayEmail),

              // ── Main Content Surface (Node 76:1735/76:1736) ──────────────
              _buildContentSurface(context),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Hero Header — dark gradient background (#0F172A → #1E3A8A),
  /// TopAppBar, avatar circle with edit badge, name and email.
  Widget _buildHeroHeader(
    BuildContext context, {
    required String name,
    required String email,
  }) {
    return Container(
      padding: const EdgeInsets.only(bottom: 96),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0F172A), // #0F172A
            Color(0xFF1E3A8A), // #1E3A8A
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // TopAppBar row (matched to Home position & sizing)
            _buildTopAppBar(context),

            const SizedBox(height: 24),

            // Avatar + name + email (Node 76:1723/1724)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildAvatarBlock(name: name, email: email),
            ),
          ],
        ),
      ),
    );
  }

  /// TopAppBar: white hamburger left, "Profile" center (24px Bold white),
  /// white notification bell right — aligned with Home/Classes/Assignments.
  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hamburger — Node 76:1715
          IconButton(
            key: const Key('profile_menu_button'),
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 24),
            onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
            tooltip: 'Menu',
          ),

          // "Profile" title — Node 76:1718/76:1719
          Text(
            AppStrings.tr(
              'profile_title',
              ref.watch(appLocaleProvider).languageCode,
            ),
            style: GoogleFonts.hankenGrotesk(
              fontSize: 25.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 32 / 24,
            ),
          ),

          // Notification Bell (white over dark hero gradient)
          IconButton(
            key: const Key('profile_notifications_button'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () => context.push(AppRoutePaths.notifications),
            tooltip: 'Notifications',
          ),
        ],
      ),
    );
  }

  /// Avatar block: circular photo with white border, blue edit badge,
  /// name below, email below that.
  Widget _buildAvatarBlock({required String name, required String email}) {
    return Column(
      children: [
        // Avatar container (Node 76:1729/76:1730)
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // White circle avatar (96×96)
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 15,
                    offset: Offset(0, 10),
                  ),
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Container(
                  color: const Color(0xFFE2E8F0),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 52,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ),

            // Blue edit badge (Node 76:1732) — bottom-right
            Positioned(
              bottom: 0,
              right: 0,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () =>
                    GoRouter.of(context).push(AppRoutePaths.parentPersonalInfo),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1E4ED8),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D000000),
                        blurRadius: 1,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Name — Authoritative Parent Name — 24px SemiBold white
        Text(
          name,
          key: const Key('profile_parent_name'),
          style: GoogleFonts.hankenGrotesk(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: Colors.white,
            height: 32 / 24,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 4),

        // Email — Authoritative Parent Email — 14px Regular white 80% opacity
        Text(
          email,
          key: const Key('profile_parent_email'),
          style: GoogleFonts.hankenGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Colors.white.withValues(alpha: 0.8),
            height: 20 / 14,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// White card surface overlapping the hero by 32px (Node 76:1736).
  /// Contains "Account Overview" heading, menu list card, and Delete Account row.
  Widget _buildContentSurface(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -32),
      child: Container(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        decoration: BoxDecoration(
          color: context.themed(Colors.white, AppDarkColors.background),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0F172A),
              blurRadius: 25,
              offset: Offset(0, 20),
            ),
            BoxShadow(
              color: Color(0x1A0F172A),
              blurRadius: 10,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "Account Overview" heading (Node 76:1739/76:1740)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    AppStrings.tr(
                      'account_overview',
                      ref.watch(appLocaleProvider).languageCode,
                    ),
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 21.5,
                      fontWeight: FontWeight.w600,
                      color: context.themed(
                        const Color(0xFF0F172A),
                        AppDarkColors.textPrimary,
                      ),
                      height: 28 / 20,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Menu items card (Node 76:1741)
                _buildMenuCard(context),

                const SizedBox(height: 20),

                // Sign Out action row (matches Hamburger Drawer Sign Out behavior)
                _buildSignOutRow(context),

                const SizedBox(height: 12),

                // Delete Account row (Node 76:1776)
                _buildDeleteAccountRow(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// White bordered card with menu items and dividers between them.
  Widget _buildMenuCard(BuildContext context) {
    final dividerColor = context.themed(
      const Color(0x33C4C5D7),
      AppDarkColors.border,
    );

    return Container(
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        border: Border.all(
          color: context.themed(
            const Color(0x4DC4C5D7), // rgba(196,197,215,0.3)
            AppDarkColors.border,
          ),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A), // rgba(15,23,42,0.05)
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ...List.generate(_menuItems.length, (index) {
            final item = _menuItems[index];
            return Column(
              children: [
                _buildMenuItem(context, item),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: dividerColor,
                  indent: 0,
                  endIndent: 0,
                ),
              ],
            );
          }),
          _buildDarkModeRow(context),
        ],
      ),
    );
  }

  Widget _buildDarkModeRow(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    final modeLabel = switch (mode) {
      ThemeMode.dark => 'Dark',
      ThemeMode.light => 'Light',
      _ => 'System default',
    };

    return InkWell(
      key: const Key('profile_app_theme_row'),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(12),
        bottomRight: Radius.circular(12),
      ),
      onTap: () => _showThemePicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.themed(
                  const Color(0xFFF1F5F9),
                  AppDarkColors.surfaceSecondary,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                mode == ThemeMode.dark
                    ? Icons.dark_mode_rounded
                    : Icons.brightness_6_outlined,
                size: 20,
                color: context.themed(
                  const Color(0xFF475569),
                  AppDarkColors.primaryForeground,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                AppStrings.tr(
                  'app_theme',
                  ref.watch(appLocaleProvider).languageCode,
                ),
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: context.themed(
                    const Color(0xFF1F2937),
                    AppDarkColors.textPrimary,
                  ),
                  height: 24 / 16,
                ),
              ),
            ),
            Text(
              modeLabel,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.themed(
                  const Color(0xFF64748B),
                  AppDarkColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  /// Single menu list item: icon left (in a rounded square bg),
  /// label (16px Medium #1F2937), chevron right.
  Widget _buildMenuItem(BuildContext context, _MenuItem item) {
    return InkWell(
      key: Key('profile_menu_${item.label.toLowerCase().replaceAll(' ', '_')}'),
      onTap: () {
        if (item.label == 'My Child') {
          // Navigate to My Child screen
          GoRouter.of(context).push(AppRoutePaths.myChildren);
        } else if (item.label == 'Security & Privacy') {
          // Navigate to Security & Privacy screen
          GoRouter.of(context).push(AppRoutePaths.parentSecurityPrivacy);
        } else if (item.label == 'Invoices') {
          // Navigate to Invoices screen
          GoRouter.of(context).push(AppRoutePaths.parentInvoices);
        } else if (item.label == 'My Profile') {
          // Navigate to Personal Information screen
          GoRouter.of(context).push(AppRoutePaths.parentPersonalInfo);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            // Icon container (Figma shows a rounded square icon bg)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: context.themed(
                  const Color(0xFFF1F5F9),
                  AppDarkColors.surfaceSecondary,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                item.icon,
                size: 20,
                color: context.themed(
                  const Color(0xFF475569),
                  AppDarkColors.textSecondary,
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Label
            Expanded(
              child: Text(
                AppStrings.tr(switch (item.label) {
                  'My Profile' => 'my_profile',
                  'My Child' => 'my_child',
                  'Security & Privacy' => 'security_privacy',
                  'Invoices' => 'invoices',
                  _ => item.label,
                }, ref.watch(appLocaleProvider).languageCode),
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: context.themed(
                    const Color(0xFF1F2937),
                    AppDarkColors.textPrimary,
                  ),
                  height: 24 / 16,
                ),
              ),
            ),

            // Chevron right (Node 76:1748 / similar)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.themed(
                const Color(0xFF94A3B8),
                AppDarkColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showIosConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
    Key? cancelKey,
    Key? confirmKey,
  }) {
    final isDark = context.isDarkMode;
    return showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoTheme(
        data: CupertinoThemeData(
          brightness: isDark ? Brightness.dark : Brightness.light,
        ),
        child: CupertinoAlertDialog(
          title: Text(
            title,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppDarkColors.textPrimary
                  : const Color(0xFF0F172A),
            ),
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              message,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: isDark
                    ? AppDarkColors.textSecondary
                    : const Color(0xFF475569),
                height: 1.35,
              ),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              key: cancelKey,
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppDarkColors.primaryForeground
                      : const Color(0xFF0037B1),
                ),
              ),
            ),
            CupertinoDialogAction(
              key: confirmKey,
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await onConfirm();
              },
              child: Text(
                confirmLabel,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppDarkColors.error : const Color(0xFFEF4444),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Log Out action row above Delete Account with Cool Slate Gray styling
  /// (#F1F5F9 fill / #475569 text), iOS confirmation dialog, and exact
  /// Hamburger Drawer Sign Out behavior.
  Widget _buildSignOutRow(BuildContext context) {
    return InkWell(
      key: const Key('profile_sign_out_button'),
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        _showIosConfirmDialog(
          context: context,
          title: 'Log Out of Your Account?',
          message: 'You will need to sign in again to access your child\'s classes and updates.',
          confirmLabel: 'Log Out',
          cancelKey: const Key('profile_logout_cancel_button'),
          confirmKey: const Key('profile_logout_confirm_button'),
          onConfirm: () async {
            final authController = ref.read(authControllerProvider.notifier);
            await authController.logout();
            final rootContext = rootNavigatorKey.currentContext;
            if (rootContext != null && rootContext.mounted) {
              rootContext.go(AppRoutePaths.login);
            } else if (context.mounted) {
              GoRouter.maybeOf(context)?.go(AppRoutePaths.login);
            }
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: context.themed(const Color(0xFFF1F5F9), AppDarkColors.surface),
          border: Border.all(
            color: context.themed(
              const Color(0xFFE2E8F0),
              AppDarkColors.border,
            ),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              size: 20,
              color: context.themed(
                const Color(0xFF475569),
                AppDarkColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                AppStrings.tr(
                  'logout',
                  ref.watch(appLocaleProvider).languageCode,
                ),
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: context.themed(
                    const Color(0xFF475569),
                    AppDarkColors.textSecondary,
                  ),
                  height: 24 / 16,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.themed(
                const Color(0xFF475569),
                AppDarkColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Delete Account danger row (Node 76:1776).
  /// Background: rgba(255,218,214,0.2), border: rgba(255,218,214,0.5), radius 12.
  /// Red trash icon, "Delete Account" in red (#EF4444), chevron right.
  Widget _buildDeleteAccountRow(BuildContext context) {
    return InkWell(
      key: const Key('delete_account_button'),
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        _showIosConfirmDialog(
          context: context,
          title: 'Delete Account',
          message: 'You will be taken to Data & Privacy to check eligibility and confirm deletion.',
          confirmLabel: 'Continue',
          cancelKey: const Key('delete_account_cancel_button'),
          confirmKey: const Key('delete_account_confirm_button'),
          onConfirm: () async {
            if (context.mounted) {
              GoRouter.of(context).push(AppRoutePaths.parentDataPrivacy);
            }
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: context.themed(
            const Color(0x33FFDAD6), // rgba(255,218,214,0.2)
            AppDarkColors.errorBg,
          ),
          border: Border.all(
            color: context.themed(
              const Color(0x80FFDAD6), // rgba(255,218,214,0.5)
              const Color(0x4DEF4444),
            ),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Red trash icon
            Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: context.themed(
                const Color(0xFFEF4444),
                AppDarkColors.error,
              ),
            ),

            const SizedBox(width: 16),

            // "Delete Account" label
            Expanded(
              child: Text(
                AppStrings.tr(
                  'delete_account',
                  ref.watch(appLocaleProvider).languageCode,
                ),
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: context.themed(
                    const Color(0xFFEF4444),
                    AppDarkColors.error,
                  ),
                  height: 24 / 16,
                ),
              ),
            ),

            // Chevron right (also red in Figma)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.themed(
                const Color(0xFFEF4444),
                AppDarkColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menu item descriptor.
class _MenuItem {
  const _MenuItem({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
