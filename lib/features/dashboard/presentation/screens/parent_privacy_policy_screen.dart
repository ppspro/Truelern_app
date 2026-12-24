import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/security_privacy_sub_app_bar.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';

/// Screen 6 — Privacy Policy.
///
/// Clean, highly readable policy document screen matching TrueLern visual language:
/// - Gradient canvas background
/// - Top App Bar
/// - White rounded card container with subtle shadow
/// - Policy title, "Last updated", structured numbered sections, paragraphs, bullet lists
class ParentPrivacyPolicyScreen extends StatelessWidget {
  const ParentPrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('parent_privacy_policy_screen'),
      backgroundColor: context.themed(
        const Color(0xFFFAF8FF),
        AppDarkColors.background,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.themedColors(
              const [Color(0xFFF3E8FF), Color(0xFFE0F2FE), Color(0xFFFFFFFF)],
              AppDarkColors.canvasGradient,
            ),
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SecurityPrivacySubAppBar(title: 'Privacy Policy'),
              Expanded(
                child: AppRefreshIndicator(
                  onRefresh: () async {
                    await Future.delayed(const Duration(milliseconds: 300));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Learn how we collect, use, and protect your data.',
                              style: AppTypography.bodyMedium.copyWith(
                                color: context.themed(
                                  const Color(0xFF64748B),
                                  AppDarkColors.textSecondary,
                                ),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () async {
                                final uri = Uri.parse('https://truelern.visital.in/privacy-policy');
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              },
                              icon: const Icon(Icons.open_in_new_rounded, size: 16),
                              label: const Text('Open latest web version'),
                            ),
                            const SizedBox(height: 18),

                            // Policy Document Card
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: context.themed(
                                  Colors.white,
                                  AppDarkColors.surface,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: context.themed(
                                    const Color(0xFFE2E8F0),
                                    AppDarkColors.border,
                                  ),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x08000000),
                                    blurRadius: 12,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TrueLern Privacy Policy',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: context.themed(
                                        const Color(0xFF0F172A),
                                        AppDarkColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 14,
                                        color: context.themed(
                                          const Color(0xFF94A3B8),
                                          AppDarkColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Last updated: 01 September 2026',
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: context.themed(
                                              const Color(0xFF64748B),
                                              AppDarkColors.textMuted,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Divider(
                                    color: context.themed(
                                      const Color(0xFFF1F5F9),
                                      AppDarkColors.border,
                                    ),
                                    height: 1,
                                  ),
                                  const SizedBox(height: 20),

                                  _buildSectionTitle(
                                    context,
                                    '1. Introduction',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'This Privacy Policy explains how TrueLern collects, uses, and protects your personal and educational information when you and your children access our mobile applications, web portals, and learning management services.',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '2. Information We Collect',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'We collect information necessary to deliver educational courses, monitor academic progress, and manage parental oversight:',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Personal Information: Parent name, email address, phone number, and physical billing address.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Child / Student Information: Student name, grade, enrolled cohorts, and student identification code.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Learning Activity & Progress: Live class attendance, homework submissions, teacher evaluations, and assessment scores.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Technical Information: Device model, operating system, and IP address for secure session verification.',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '3. How We Use Your Information',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'We use the gathered information strictly for educational services:',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Delivering interactive live classroom sessions and recorded tutorials.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Facilitating communication between teachers, students, and parents.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Sending schedule alerts, assignment reminders, and academic report cards.',
                                  ),
                                  _buildBulletPoint(
                                    context,
                                    'Preventing unauthorized access and ensuring platform security.',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '4. Data Sharing & Protection',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'TrueLern does NOT sell, rent, or monetize your personal or student data to advertisers or third parties. Information is only shared with authorized educational staff and essential platform sub-processors (such as secure video conferencing and push notifications).',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '5. Children\'s Privacy',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'We strictly uphold student data privacy standards in accordance with applicable child privacy protections. Student accounts are established under verifiable parental consent, and only parents or school guardians may configure accounts.',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '6. Security & Encryption',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'All sensitive traffic is encrypted using TLS 1.3 in transit and AES-256 at rest. Authentication credentials are protected with salted hashing and hardware-backed secure storage.',
                                  ),

                                  _buildSectionTitle(
                                    context,
                                    '7. Contact Our Data Protection Officer',
                                  ),
                                  _buildParagraph(
                                    context,
                                    'If you have questions about your privacy rights or wish to inspect your recorded data, contact our security team at privacy@truelern.com.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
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

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: context.themed(
            const Color(0xFF0F172A),
            AppDarkColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildParagraph(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 13.5,
          height: 1.5,
          color: context.themed(
            const Color(0xFF475569),
            AppDarkColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: GoogleFonts.hankenGrotesk(
              color: context.themed(
                AppColors.primary,
                AppDarkColors.primaryForeground,
              ),
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13,
                height: 1.45,
                color: context.themed(
                  const Color(0xFF475569),
                  AppDarkColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
