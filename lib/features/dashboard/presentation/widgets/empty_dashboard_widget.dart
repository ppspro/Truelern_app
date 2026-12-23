import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Displayed when the authenticated parent has no linked children.
///
/// Per governance rules (docs/project-source-of-truth/18-PARENT-FLUTTER-IMPLEMENTATION-BLUEPRINT.md §4.1):
/// "If GET /api/parent/children returns an empty array, the dashboard locks tabs
/// and renders an onboarding prompt: 'No ward linked. Contact your admissions counselor.'"
///
/// DO NOT add a child-creation flow here. POST /api/parent/children does not exist.
class EmptyDashboardWidget extends StatelessWidget {
  const EmptyDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.appColors.brandForeground.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.child_care_rounded,
                size: 40,
                color: context.appColors.brandForeground,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Child Linked',
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your account does not have any linked children yet.\n\nPlease contact your admissions counselor to get your child enrolled and linked to your account.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: context.appColors.brandForeground.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.appColors.brandForeground.withValues(
                    alpha: 0.25,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phone_outlined,
                    size: 18,
                    color: context.appColors.brandForeground,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Contact Admissions',
                    style: AppTypography.titleSmall.copyWith(
                      color: context.appColors.brandForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
