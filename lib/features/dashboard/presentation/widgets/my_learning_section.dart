import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/dashboard_entity.dart';

/// My Learning Section matching Figma Node 58:1377 (Student Dashboard).
class MyLearningSection extends StatelessWidget {
  const MyLearningSection({super.key, this.enrolledBatches = const []});

  final List<EnrolledBatchEntity> enrolledBatches;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    String tr(String key) => AppStrings.tr(key, languageCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            tr('my_learning'),
            style: AppTypography.titleMedium.copyWith(
              fontSize: 21.5,
              fontWeight: FontWeight.w700,
              color: context.themed(
                const Color(0xFF1A1B23),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
        ),
        if (enrolledBatches.isNotEmpty) ...[
          for (int i = 0; i < enrolledBatches.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _CourseCard(
              key: Key('dashboard_progress_card_$i'),
              onTap: () => context.push(AppRoutePaths.learningProgress),
              icon: i % 2 == 0
                  ? Icons.menu_book_rounded
                  : Icons.lightbulb_outline_rounded,
              iconColor: i % 2 == 0
                  ? const Color(0xFF14B8A6)
                  : const Color(0xFFFB7185),
              iconBg: i % 2 == 0
                  ? const Color(0x1A14B8A6)
                  : const Color(0x1AFB7185),
              statusPill: enrolledBatches[i].courseName ?? 'Junior Foundation',
              title: enrolledBatches[i].batchName,
              progressPercent: enrolledBatches[i].progressPercentage != null
                  ? (enrolledBatches[i].progressPercentage! / 100.0).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0,
              completedText: tr('progress'),
              percentageText: enrolledBatches[i].progressPercentage != null
                  ? '${enrolledBatches[i].progressPercentage!.toInt()}%'
                  : '--',
              scheduleText: enrolledBatches[i].instructor != null
                  ? '${tr('instructor')}: ${enrolledBatches[i].instructor}'
                  : tr('scheduled_class'),
            ),
          ],
        ] else ...[
          InkWell(
            key: const Key('dashboard_progress_empty_card'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push(AppRoutePaths.learningProgress),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                color: context.themed(Colors.white, AppDarkColors.surface),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.themed(
                    const Color(0x80E2E1ED),
                    AppDarkColors.border,
                  ),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0x1A14B8A6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFF14B8A6),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('no_enrolled_courses'),
                          style: AppTypography.titleMedium.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.themed(
                              const Color(0xFF1A1B23),
                              AppDarkColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr('explore_courses'),
                          style: AppTypography.bodySmall.copyWith(
                            color: context.themed(
                              const Color(0xFF434655),
                              AppDarkColors.textSecondary,
                            ),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CourseCard extends StatefulWidget {
  const _CourseCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.statusPill,
    required this.title,
    required this.progressPercent,
    required this.completedText,
    required this.percentageText,
    required this.scheduleText,
    this.onTap,
  });

  static const String _backdropUrl =
      'https://images.higgs.ai/?default=1&output=webp&url=https%3A%2F%2Fd8j0ntlcm91z4.cloudfront.net%2Fuser_38xzZboKViGWJOttwIXH07lWA1P%2Fhf_20260423_164207_f243351d-ed59-48ec-83a0-a5e996bdbe3c.png&w=1280&q=85';

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String statusPill;
  final String title;
  final double progressPercent;
  final String completedText;
  final String percentageText;
  final String scheduleText;
  final VoidCallback? onTap;

  @override
  State<_CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<_CourseCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = context.themed(Colors.white, AppDarkColors.surface);
    final scrimEndColor = isDark
        ? AppDarkColors.surface.withValues(alpha: 0.35)
        : const Color.fromRGBO(255, 255, 255, 0.25);

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.themed(
              const Color(0x80E2E1ED),
              AppDarkColors.border,
            ),
            width: 1,
          ), // rgba(226, 225, 237, 0.5)
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.25,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                      child: Image.network(
                        _CourseCard._backdropUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: const [0.0, 0.35, 1.0],
                        colors: [
                          surfaceColor,
                          surfaceColor,
                          scrimEndColor,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: widget.onTap,
                  onHighlightChanged: (highlighted) {
                    if (_pressed != highlighted) {
                      setState(() => _pressed = highlighted);
                    }
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Padding(
                    padding: const EdgeInsets.all(21),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: widget.iconBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                widget.icon,
                                color: widget.iconColor,
                                size: 20,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: widget.iconBg,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                widget.statusPill,
                                style: AppTypography.labelSmall.copyWith(
                                  color: widget.iconColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.title,
                          style: AppTypography.titleMedium.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.themed(
                              const Color(0xFF1A1B23),
                              AppDarkColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.completedText,
                              style: AppTypography.labelSmall.copyWith(
                                color: context.themed(
                                  const Color(0xFF434655),
                                  AppDarkColors.textSecondary,
                                ),
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              widget.percentageText,
                              style: AppTypography.labelSmall.copyWith(
                                color: widget.iconColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9999),
                          child: LinearProgressIndicator(
                            value: widget.progressPercent,
                            backgroundColor: context.themed(
                              const Color(0xFFF1F5F9), // #f1f5f9
                              AppDarkColors.surfaceSecondary,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              widget.iconColor,
                            ),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 13,
                              color: context.themed(
                                const Color(0xFF434655),
                                AppDarkColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.scheduleText,
                              style: AppTypography.bodySmall.copyWith(
                                color: context.themed(
                                  const Color(0xFF434655),
                                  AppDarkColors.textSecondary,
                                ),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
