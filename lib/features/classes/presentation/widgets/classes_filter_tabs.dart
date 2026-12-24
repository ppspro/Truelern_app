import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Horizontal filter tabs matching Figma Node `76:1880`.
///
/// Options:
/// - Upcoming (Active by default in Figma: #0037B1 blue, white text)
/// - Completed
/// - Missed
/// - Cancelled
///
/// Inactive styling:
/// - White background
/// - Border: rgba(196,197,215,0.3)
/// - Text: #0F172A, 12px Medium, tracking 0.5px
class ClassesFilterTabs extends ConsumerWidget {
  const ClassesFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  static const filters = ['Upcoming', 'Completed', 'Missed', 'Cancelled'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLocaleProvider).languageCode;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected =
              filter.toLowerCase() == selectedFilter.toLowerCase();

          return Material(
            color: Colors.transparent,
            child: InkWell(
              key: Key('classes_filter_${filter.toLowerCase()}'),
              onTap: () => onFilterChanged(filter),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.themed(
                          const Color(0xFF0037B1),
                          AppDarkColors.primary,
                        )
                      : context.themed(Colors.white, AppDarkColors.surface),
                  borderRadius: BorderRadius.circular(9999),
                  border: isSelected
                      ? null
                      : Border.all(
                          color: context.themed(
                            const Color(0xFFC4C5D7).withValues(alpha: 0.5),
                            AppDarkColors.border,
                          ),
                          width: 1,
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 1,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    AppStrings.tr(filter.toLowerCase(), lang),
                    style: AppTypography.labelMedium.copyWith(
                      color: isSelected
                          ? Colors.white
                          : context.themed(
                              const Color(0xFF0F172A),
                              AppDarkColors.textPrimary,
                            ),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
