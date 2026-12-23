import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable top navigation header for TrueLern Parent Security & Privacy sub-screens.
/// Follows the exact design pattern of [ParentLoginMethodsScreen] and [ParentLoginDevicesScreen].
class SecurityPrivacySubAppBar extends StatelessWidget {
  const SecurityPrivacySubAppBar({
    super.key,
    required this.title,
    this.onBackPressed,
  });

  final String title;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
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
              title,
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
