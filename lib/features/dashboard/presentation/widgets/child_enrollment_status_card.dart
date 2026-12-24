import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

enum ChildPreEnrollmentStage {
  demoPending,
  demoBooked,
  demoMissed,
  demoCancelled,
  waitingForAdmin,
  paymentPending,
}

/// Dashboard fallback card shown for an active child who is not yet enrolled,
/// directing parents to their next required step (Demo / Admin Review / Payment).
class ChildEnrollmentStatusCard extends StatelessWidget {
  const ChildEnrollmentStatusCard({
    super.key,
    required this.stage,
    required this.childFirstName,
    required this.onActionTap,
    this.demoSummary,
    this.canJoinDemo = false,
  });

  final ChildPreEnrollmentStage stage;
  final String childFirstName;
  final VoidCallback onActionTap;
  final String? demoSummary;
  final bool canJoinDemo;

  @override
  Widget build(BuildContext context) {
    final displayChild =
        childFirstName.trim().isNotEmpty ? childFirstName.trim() : 'Your child';

    final Color accentColor;
    final IconData icon;
    final String badgeText;
    final String title;
    final String subtitle;
    final String buttonLabel;

    switch (stage) {
      case ChildPreEnrollmentStage.demoPending:
        accentColor = const Color(0xFF7C3AED);
        icon = Icons.play_lesson_rounded;
        badgeText = 'Demo Pending';
        title = 'Take Free Demo Session';
        subtitle =
            '$displayChild has not completed a demo session yet. Book or join a demo to get started.';
        buttonLabel = 'Go to Demo Session';
      case ChildPreEnrollmentStage.demoBooked:
        accentColor = canJoinDemo
            ? const Color(0xFF059669)
            : const Color(0xFF1E4ED8);
        icon = canJoinDemo
            ? Icons.videocam_rounded
            : Icons.event_available_rounded;
        badgeText = canJoinDemo ? 'Join Window Open' : 'Demo Booked';
        title = 'Demo Session Booked';
        final details = (demoSummary ?? '').trim();
        subtitle = canJoinDemo
            ? (details.isNotEmpty
                  ? '$details\nYour demo class is ready to join now.'
                  : 'Your demo class is ready to join now.')
            : (details.isNotEmpty
                  ? '$details\nJoin link will appear shortly before class.'
                  : 'Your demo class is confirmed. Join link will appear shortly before class.');
        buttonLabel = canJoinDemo ? 'Join Demo Class' : 'View Demo Details';
      case ChildPreEnrollmentStage.demoMissed:
        accentColor = const Color(0xFFD97706);
        icon = Icons.event_busy_rounded;
        badgeText = 'Demo Missed';
        title = 'Missed Demo — Book Again';
        subtitle =
            '$displayChild did not attend the scheduled demo session. Book another time slot to continue.';
        buttonLabel = 'Rebook Demo Session';
      case ChildPreEnrollmentStage.demoCancelled:
        accentColor = const Color(0xFF64748B);
        icon = Icons.cancel_outlined;
        badgeText = 'Demo Cancelled';
        title = 'Demo Session Cancelled';
        subtitle =
            'The scheduled demo for $displayChild was cancelled. Pick a new time slot to continue.';
        buttonLabel = 'Book Demo Session';
      case ChildPreEnrollmentStage.waitingForAdmin:
        accentColor = const Color(0xFFD97706);
        icon = Icons.hourglass_top_rounded;
        badgeText = 'Awaiting Approval';
        title = 'Waiting for Admin Enrollment';
        subtitle =
            '$displayChild completed the demo session. Admin review & enrollment are in progress.';
        buttonLabel = 'View Enrollment Status';
      case ChildPreEnrollmentStage.paymentPending:
        accentColor = const Color(0xFF059669);
        icon = Icons.receipt_long_rounded;
        badgeText = 'Payment Due';
        title = 'Enrollment Approved — Complete Payment';
        subtitle =
            '$displayChild is approved for enrollment. Complete invoice payment to unlock live classes.';
        buttonLabel = 'View Invoices & Pay';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'ENROLLMENT STATUS',
            style: AppTypography.labelSmall.copyWith(
              color: context.themed(
                AppColors.textPrimary,
                AppDarkColors.textPrimary,
              ),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              fontSize: 13,
            ),
          ),
        ),
        InkWell(
          key: const Key('child_enrollment_status_card'),
          onTap: onActionTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
            decoration: BoxDecoration(
              color: context.themed(Colors.white, AppDarkColors.surface),
              borderRadius: BorderRadius.circular(16),
              border: Border(
                left: BorderSide(
                  color: accentColor,
                  width: 4,
                ),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: accentColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              badgeText,
                              style: AppTypography.labelSmall.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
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
                            subtitle,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.themed(
                                const Color(0xFF434655),
                                AppDarkColors.textSecondary,
                              ),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    key: const Key('child_status_action_button'),
                    onPressed: onActionTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E4ED8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      buttonLabel,
                      style: AppTypography.buttonText.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
