import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/dashboard_entity.dart';

/// 2x2 Bento Grid displaying real API-backed child progress snapshot metrics
/// with bold tabular numerals and tactile press feedback.
class BentoSnapshotGrid extends ConsumerWidget {
  const BentoSnapshotGrid({
    super.key,
    required this.dashboard,
    this.activeTopic = 'Curriculum',
  });

  final DashboardEntity dashboard;
  final String activeTopic;

  Color _trendColor(BuildContext context, String? trend) {
    final lower = (trend ?? '').toLowerCase();
    if (lower.startsWith('+') && !lower.startsWith('+0%')) {
      return context.themed(const Color(0xFF059669), AppDarkColors.success);
    }
    if (lower.startsWith('-')) {
      return context.themed(const Color(0xFFDC2626), AppDarkColors.error);
    }
    return context.themed(const Color(0xFF64748B), AppDarkColors.textMuted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(appLocaleProvider).languageCode;
    final assignmentsPending = dashboard.pendingAssignmentsCount != null
        ? '${dashboard.pendingAssignmentsCount}'
        : '0';

    final attendancePercentage = dashboard.attendanceRate != null
        ? '${dashboard.attendanceRate!.round()}%'
        : '0%';

    final rawTrend = dashboard.attendanceTrendLabel;
    final trendLabel = switch (rawTrend) {
      null => AppStrings.tr('no_attendance_history', lang),
      'Not attempted this week' =>
        AppStrings.tr('not_attempted_this_week', lang),
      'No attendance history' => AppStrings.tr('no_attendance_history', lang),
      _ => rawTrend,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _BentoCard(
                key: const Key('bento_counselor_card'),
                backgroundColor: context.themed(
                  Colors.white,
                  AppDarkColors.surface,
                ),
                borderColor: context.themed(
                  const Color(0xFFE2E8F0),
                  AppDarkColors.border,
                ),
                icon: Icons.support_agent_rounded,
                iconColor: context.themed(
                  const Color(0xFF0037B1),
                  AppDarkColors.primaryForeground,
                ),
                label: AppStrings.tr('counselor_label', lang),
                labelColor: context.themed(
                  const Color(0xFF475569),
                  AppDarkColors.textSecondary,
                ),
                value: AppStrings.tr('support', lang),
                valueColor: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textPrimary,
                ),
                onTap: () => context.push(AppRoutePaths.parentCounselor),
                footer: Text(
                  AppStrings.tr('book_guidance', lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.themed(
                      const Color(0xFF64748B),
                      AppDarkColors.textMuted,
                    ),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BentoCard(
                key: const Key('bento_attendance_card'),
                backgroundColor: context.themed(
                  Colors.white,
                  AppDarkColors.surface,
                ),
                borderColor: context.themed(
                  const Color(0xFFE2E8F0),
                  AppDarkColors.border,
                ),
                icon: Icons.calendar_today_rounded,
                iconColor: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textSecondary,
                ),
                label: AppStrings.tr('attendance_label', lang),
                labelColor: context.themed(
                  const Color(0xFF475569),
                  AppDarkColors.textSecondary,
                ),
                value: attendancePercentage,
                valueColor: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textPrimary,
                ),
                onTap: () => context.push(AppRoutePaths.learningProgress),
                footer: Text(
                  trendLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: _trendColor(context, trendLabel),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _BentoCard(
                key: const Key('bento_assignments_card'),
                backgroundColor: context.themed(
                  const Color(0x168A4CFC),
                  const Color(0x268A4CFC),
                ),
                borderColor: const Color(0x338A4CFC),
                icon: Icons.assignment_outlined,
                iconColor: context.themed(
                  const Color(0xFF7C3AED),
                  const Color(0xFFA78BFA),
                ),
                label: AppStrings.tr('assignments_label', lang),
                labelColor: context.themed(
                  const Color(0xFF6D28D9),
                  const Color(0xFFC4B5FD),
                ),
                value: assignmentsPending,
                valueColor: context.themed(
                  const Color(0xFF5B21B6),
                  const Color(0xFFDDD6FE),
                ),
                onTap: () => context.go(AppRoutePaths.parentAssignments),
                footer: Text(
                  AppStrings.tr('pending', lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.themed(
                      const Color(0xFF475569),
                      AppDarkColors.textSecondary,
                    ),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BentoCard(
                key: const Key('bento_topic_card'),
                backgroundColor: context.themed(
                  const Color(0x1606B6D4),
                  const Color(0x2206B6D4),
                ),
                borderColor: const Color(0x3306B6D4),
                icon: Icons.lightbulb_outline_rounded,
                iconColor: context.themed(
                  const Color(0xFF0E7490),
                  const Color(0xFF22D3EE),
                ),
                label: AppStrings.tr('current_topic_label', lang),
                labelColor: context.themed(
                  const Color(0xFF0E7490),
                  const Color(0xFF67E8F9),
                ),
                value: activeTopic,
                valueColor: context.themed(
                  const Color(0xFF0F172A),
                  AppDarkColors.textPrimary,
                ),
                isTopicText: true,
                footer: const SizedBox.shrink(),
                onTap: () =>
                    context.push(AppRoutePaths.topicDetail, extra: activeTopic),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    super.key,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.labelColor,
    required this.value,
    this.valueColor,
    required this.footer,
    this.isTopicText = false,
    this.onTap,
  });

  final Color backgroundColor;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final String value;
  final Color? valueColor;
  final Widget footer;
  final bool isTopicText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 124,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: iconColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: labelColor ?? const Color(0xFF475569),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (isTopicText)
              Text(
                value,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: valueColor ?? const Color(0xFF0F172A),
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            else
              Text(
                value,
                style: AppTypography.metric.copyWith(
                  color: valueColor ?? const Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            footer,
          ],
        ),
      ),
    );
  }
}
