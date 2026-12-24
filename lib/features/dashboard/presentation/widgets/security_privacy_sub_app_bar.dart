import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable top navigation header for TrueLern Parent Security & Privacy sub-screens.
/// Follows the exact design pattern of [ParentLoginMethodsScreen] and [ParentLoginDevicesScreen].
class SecurityPrivacySubAppBar extends ConsumerWidget {
  const SecurityPrivacySubAppBar({
    super.key,
    required this.title,
    this.onBackPressed,
  });

  final String title;
  final VoidCallback? onBackPressed;

  static String _localizedTitle(String raw, String lang) {
    return switch (raw) {
      'Recent Security Activity' => AppStrings.tr(
        'recent_security_activity',
        lang,
      ),
      'Personal Information' => AppStrings.tr('personal_information', lang),
      'Privacy Preferences' => AppStrings.tr('privacy_preferences', lang),
      'Communication Preferences' => AppStrings.tr(
        'communication_preferences',
        lang,
      ),
      'Data & Privacy' => AppStrings.tr('data_privacy', lang),
      'Privacy Policy' => AppStrings.tr('privacy_policy', lang),
      'Terms & Conditions' => AppStrings.tr('terms_conditions', lang),
      _ => raw,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLocaleProvider).languageCode;
    final displayTitle = _localizedTitle(title, lang);
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Back button
          InkWell(
            key: const Key('btn_back_sub_app_bar'),
            onTap:
                onBackPressed ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutePaths.parentSecurityPrivacy);
                  }
                },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              displayTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textPrimary,
                ),
              ),
            ),
          ),
          // Balancer on right so title remains precisely centered
          const SizedBox(width: 36),
        ],
      ),
    );
  }
}
