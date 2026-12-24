import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Empty state widget for the Class Schedule (SCR-13).
///
/// Displayed when the verified API returns `HTTP 200` with an empty array `[]`.
/// Follows Figma typography, spacing, and neutral color tokens.
/// Does not invent fake classes.
class EmptyClassesWidget extends ConsumerWidget {
  const EmptyClassesWidget({super.key, this.childName, this.onRefresh});

  /// Name of the active ward.
  final String? childName;

  /// Optional pull-to-refresh callback.
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLocaleProvider).languageCode;
    final title = childName != null && childName!.isNotEmpty
        ? AppStrings.tr('no_classes_for', lang).replaceAll('{name}', childName!)
        : AppStrings.tr('no_classes', lang);

    final subtitle = childName != null && childName!.isNotEmpty
        ? AppStrings.tr(
            'no_classes_for_desc',
            lang,
          ).replaceAll('{name}', childName!)
        : AppStrings.tr('no_classes_desc', lang);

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
                Icons.event_busy_rounded,
                size: 40,
                color: context.appColors.brandForeground,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: AppTypography.titleLarge.copyWith(
                color: context.appColors.textPrimary,
                fontSize: 19.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRefresh != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(AppStrings.tr('check_for_updates', lang)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.appColors.brandForeground,
                  side: BorderSide(color: context.appColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: AppTypography.titleSmall,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
