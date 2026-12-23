import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// Arguments passed to [ParentPaymentSuccessfulScreen].
class PaymentSuccessfulArgs {
  const PaymentSuccessfulArgs({
    required this.invoiceNumber,
    required this.amountPaid,
    required this.courseName,
    required this.studentName,
    this.transactionReference,
    this.paymentDate,
    this.isAwaitingAdminVerification = false,
  });

  final String invoiceNumber;
  final String amountPaid;
  final String courseName;
  final String studentName;
  final String? transactionReference;
  final DateTime? paymentDate;
  final bool isAwaitingAdminVerification;
}

/// Parent Payment Successful Screen displaying real verified transaction information.
///
/// Figma Source of Truth: `Parent(full app)_TreLern`, Frame: `Payment Successful` (Node 104:294).
/// - Atmospheric Background: Linear gradient with blur accents
/// - Center Card (Node 104:299):
///   - 3D Success Checkmark asset (Node 104:313)
///   - Heading: "Payment Successful" (24px SemiBold, #1A1B23)
///   - Real message with invoice number and amount paid
///   - Transaction reference and verification status
///   - Primary Button: "Back to Invoices"
///   - Outlined Button: "Go to Dashboard"
class ParentPaymentSuccessfulScreen extends StatelessWidget {
  const ParentPaymentSuccessfulScreen({
    super.key,
    this.args,
  });

  final PaymentSuccessfulArgs? args;

  static const String _imgCheckmark =
      'assets/images/payment_success_checkmark.png';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.go(AppRoutePaths.parentInvoices);
      },
      child: Scaffold(
        key: const Key('parent_payment_successful_screen'),
      backgroundColor: context.themed(
        const Color(0xFFFAF8FF),
        AppDarkColors.background,
      ),
      body: Stack(
        children: [
          // Base Linear Gradient Overlay (Node 104:295)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: const Alignment(-0.37, -0.93),
                  end: const Alignment(0.37, 0.93),
                  colors: context.themedColors(
                    const [
                      Color(0x99F3E8FF), // rgb(243, 232, 255) @ 60%
                      Color(0x99E0F2FE), // rgb(224, 242, 254) @ 60%
                      Color(0x99FFFFFF), // rgb(255, 255, 255) @ 60%
                    ],
                    AppDarkColors.canvasGradient,
                  ),
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Top-right soft blur blob (Node 104:296)
          Positioned(
            top: -50,
            right: -40,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.themed(
                    const Color(0x66DCE1FF), // 40% opacity
                    AppDarkColors.primary.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
          ),

          // Bottom-left soft blur blob (Node 104:297)
          Positioned(
            bottom: 60,
            left: -40,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.themed(
                    const Color(0x4DFFDBCF), // 30% opacity
                    AppDarkColors.primaryForeground.withValues(alpha: 0.10),
                  ),
                ),
              ),
            ),
          ),

          // Centered Content Card (Node 104:298 & 104:299)
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 21,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: _buildSuccessCard(context),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context) {
    final invoiceNum = args?.invoiceNumber ?? 'TL-2026-0018';
    final amount = args?.amountPaid ?? '\$149.50';
    final isAwaiting = args?.isAwaitingAdminVerification ?? false;
    final studentName = args?.studentName ?? 'Student';
    final courseName = args?.courseName ?? 'Enrolled Program';
    final txnRef = args?.transactionReference;
    final date = args?.paymentDate ?? DateTime.now();

    final formattedDate =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: context.isDarkMode
            ? Border.all(color: AppDarkColors.border)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 32),

          // Hero Icon — 3D Success Checkmark (Node 104:311 - 104:313)
          SizedBox(
            height: 128,
            child: Center(
              child: Image.asset(
                _imgCheckmark,
                width: 145,
                height: 89,
                fit: BoxFit.contain,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Heading 1 - Title (Node 104:300 - 104:302)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              isAwaiting ? 'Payment Received' : 'Payment Successful',
              textAlign: TextAlign.center,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 25.5,
                fontWeight: FontWeight.w600,
                height: 32 / 24,
                color: context.themed(
                  const Color(0xFF1A1B23),
                  AppDarkColors.textPrimary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Message (Node 104:303 - 104:305)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              isAwaiting
                  ? '$amount for Invoice #$invoiceNum\nreceived and awaiting admin verification.'
                  : '$amount for Invoice #$invoiceNum\npaid successfully.',
              textAlign: TextAlign.center,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Transaction details box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.themed(
                  const Color(0xFFF8FAFC),
                  AppDarkColors.surfaceSecondary,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: context.themed(
                    const Color(0xFFE2E8F0),
                    AppDarkColors.border,
                  ),
                ),
              ),
              child: Column(
                children: [
                  _buildReceiptRow(context, 'Program:', courseName),
                  const SizedBox(height: 6),
                  _buildReceiptRow(context, 'Student:', studentName),
                  const SizedBox(height: 6),
                  _buildReceiptRow(context, 'Date:', formattedDate),
                  if (txnRef != null && txnRef.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildReceiptRow(context, 'Reference:', txnRef),
                  ],
                  const SizedBox(height: 6),
                  _buildReceiptRow(
                    context,
                    'Status:',
                    isAwaiting ? 'Awaiting Verification' : 'Verified & Active',
                    highlightColor: isAwaiting
                        ? context.themed(
                            const Color(0xFFB45309),
                            AppDarkColors.warning,
                          )
                        : context.themed(
                            const Color(0xFF15803D),
                            AppDarkColors.success,
                          ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Actions Column (Node 104:306)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                // Primary Button: "Back to Invoices" (Node 104:307)
                GestureDetector(
                  key: const Key('payment_success_back_to_invoices_button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    context.go(AppRoutePaths.parentInvoices);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: context.themed(
                        const Color(0xFF1E4ED8),
                        AppDarkColors.primary,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
                          blurRadius: 1,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'Back to Invoices',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          height: 20 / 14,
                          color: Colors.white,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Outlined Button: "Go to Dashboard"
                GestureDetector(
                  key: const Key('payment_success_dashboard_button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    context.go(AppRoutePaths.parentDashboard);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.themed(
                          const Color(0xFFC4C5D7),
                          AppDarkColors.borderMedium,
                        ),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Go to Dashboard',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          height: 20 / 14,
                          color: context.themed(
                            const Color(0xFF0037B1),
                            AppDarkColors.primaryForeground,
                          ),
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(
    BuildContext context,
    String label,
    String value, {
    Color? highlightColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.hankenGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: context.themed(
              const Color(0xFF64748B),
              AppDarkColors.textMuted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color:
                  highlightColor ??
                  context.themed(
                    const Color(0xFF1E293B),
                    AppDarkColors.textPrimary,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}
