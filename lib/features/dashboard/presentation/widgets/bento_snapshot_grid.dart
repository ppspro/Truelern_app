import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/dashboard_entity.dart';

/// 2x2 Bento Grid displaying real API-backed child progress snapshot metrics.
class BentoSnapshotGrid extends StatelessWidget {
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
      return context.themed(const Color(0xFF10B981), AppDarkColors.success);
    }
    if (lower.startsWith('-')) {
      return context.themed(const Color(0xFFDC2626), AppDarkColors.error);
    }
    return context.themed(const Color(0xFF64748B), AppDarkColors.textMuted);
  }

  @override
  Widget build(BuildContext context) {
    final assignmentsPending = dashboard.pendingAssignmentsCount != null
        ? '${dashboard.pendingAssignmentsCount}'
        : '0';

    final attendancePercentage = dashboard.attendanceRate != null
        ? '${dashboard.attendanceRate!.round()}%'
        : '0%';

    final trendLabel =
        dashboard.attendanceTrendLabel ?? 'No attendance history';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Card 1: Counselor
            Expanded(
              child: _BentoCard(
                key: const Key('bento_counselor_card'),
                backgroundColor: context.themed(
                  Colors.white,
                  AppDarkColors.surface,
                ),
                borderColor: context.themed(
                  const Color(0xFFE2E1ED),
                  AppDarkColors.border,
                ),
                icon: Icons.support_agent_rounded,
                iconColor: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
                label: 'Counselor',
                labelColor: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
                value: 'Guidance',
                valueColor: context.themed(
                  const Color(0xFF1A1B23),
                  AppDarkColors.textPrimary,
                ),
                onTap: () => context.push(AppRoutePaths.parentCounselor),
                footer: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 13,
                      color: context.themed(
                        const Color(0xFF0037B1),
                        AppDarkColors.primaryForeground,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Academic Support',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall.copyWith(
                          color: context.themed(
                            const Color(0xFF6B7280),
                            AppDarkColors.textMuted,
                          ),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Card 2: Attendance, with a server-derived seven-day trend.
            Expanded(
              child: _BentoCard(
                key: const Key('bento_attendance_card'),
                backgroundColor: context.themed(
                  Colors.white,
                  AppDarkColors.surface,
                ),
                borderColor: context.themed(
                  const Color(0xFFE2E1ED),
                  AppDarkColors.border,
                ),
                icon: Icons.calendar_today_rounded,
                iconColor: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
                label: 'Attendance',
                labelColor: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
                value: attendancePercentage,
                valueColor: context.themed(
                  const Color(0xFF1A1B23),
                  AppDarkColors.textPrimary,
                ),
                onTap: () => context.push(AppRoutePaths.learningProgress),
                footer: Text(
                  trendLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: _trendColor(context, trendLabel),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Card 3: Assignments
            Expanded(
              child: _BentoCard(
                key: const Key('bento_assignments_card'),
                backgroundColor: context.themed(
                  const Color(0x1A8A4CFC),
                  const Color(0x248A4CFC),
                ),
                borderColor: const Color(0x338A4CFC),
                icon: Icons.assignment_outlined,
                iconColor: context.themed(
                  const Color(0xFF8A4CFC),
                  const Color(0xFFA78BFA),
                ),
                label: 'Assignments',
                labelColor: context.themed(
                  const Color(0xFF8A4CFC),
                  const Color(0xFFA78BFA),
                ),
                value: assignmentsPending,
                valueColor: context.themed(
                  const Color(0xFF8A4CFC),
                  const Color(0xFFC4B5FD),
                ),
                onTap: () => context.go(AppRoutePaths.parentAssignments),
                footer: Text(
                  'Pending',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.themed(
                      const Color(0xFF434655),
                      AppDarkColors.textSecondary,
                    ),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Card 4: Current Topic
            Expanded(
              child: _BentoCard(
                key: const Key('bento_topic_card'),
                backgroundColor: context.themed(
                  const Color(0x1A22D3EE),
                  const Color(0x2022D3EE),
                ),
                borderColor: const Color(0x3322D3EE),
                icon: Icons.lightbulb_outline_rounded,
                iconColor: const Color(0xFF0891B2),
                label: 'Current Topic',
                labelColor: context.themed(
                  const Color(0xFF0891B2),
                  const Color(0xFF22D3EE),
                ),
                value: activeTopic,
                valueColor: context.themed(
                  const Color(0xFF1A1B23),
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
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 118,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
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
                        color: labelColor ?? const Color(0xFF434655),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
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
                  style: AppTypography.titleSmall.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(0xFF1A1B23),
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              else
                Text(
                  value,
                  style: AppTypography.displayMedium.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? const Color(0xFF1A1B23),
                    height: 1.05,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              footer,
            ],
          ),
        ),
      ),
    );
  }
}
