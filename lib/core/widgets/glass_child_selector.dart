import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Modern iOS-style blue-tinted frosted glass trigger pill for selecting an
/// active child/student across TrueLern screens.
class GlassChildSelectorPill extends StatelessWidget {
  const GlassChildSelectorPill({
    super.key,
    this.pillKey,
    required this.label,
    required this.initialText,
    this.avatarUrl,
    this.fallbackAsset,
    this.showDropdownIcon = true,
    this.onTap,
    this.maxLabelWidth = 140.0,
    this.horizontalPadding = 14.0,
    this.verticalPadding = 8.0,
  });

  final Key? pillKey;
  final String label;
  final String initialText;
  final String? avatarUrl;
  final String? fallbackAsset;
  final bool showDropdownIcon;
  final VoidCallback? onTap;
  final double maxLabelWidth;
  final double horizontalPadding;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9999),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0037B1).withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: pillKey,
              onTap: onTap,
              borderRadius: BorderRadius.circular(9999),
              splashColor: Colors.white.withValues(alpha: 0.20),
              highlightColor: Colors.white.withValues(alpha: 0.12),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0037B1).withValues(alpha: 0.80),
                      const Color(0xFF2563EB).withValues(alpha: 0.58),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.52),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.75),
                          width: 1.0,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _buildAvatarContent(),
                    ),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxLabelWidth),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.hankenGrotesk(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    if (showDropdownIcon) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withValues(alpha: 0.94),
                        size: 18,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarContent() {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return Image.network(
        avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialBadge(),
      );
    }
    if (fallbackAsset != null && fallbackAsset!.isNotEmpty) {
      return Image.asset(
        fallbackAsset!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialBadge(),
      );
    }
    return _buildInitialBadge();
  }

  Widget _buildInitialBadge() {
    return Center(
      child: Text(
        initialText,
        style: GoogleFonts.hankenGrotesk(
          color: const Color(0xFF0037B1),
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Anchored iOS pull-down style frosted glass menu with subtle blue tint,
/// matching [GlassChildSelectorPill].
Future<void> showGlassChildPopoverMenu({
  required BuildContext anchorContext,
  required String title,
  required Widget Function(BuildContext dialogContext) contentBuilder,
  Widget Function(BuildContext dialogContext)? footerBuilder,
  bool showCloseButton = false,
  double preferredWidth = 336.0,
}) {
  final MediaQueryData mediaQuery = MediaQuery.of(anchorContext);
  final Size screenSize = mediaQuery.size;
  final EdgeInsets safePadding = mediaQuery.padding;

  final double menuWidth = math.min(preferredWidth, screenSize.width - 32.0);
  double left = (screenSize.width - menuWidth) / 2;
  double? top = safePadding.top + 88.0;
  double? bottom;
  bool openUpwards = false;
  Alignment scaleAlignment = Alignment.topCenter;

  final RenderObject? renderObject = anchorContext.findRenderObject();
  if (renderObject is RenderBox && renderObject.hasSize) {
    final Offset topLeft = renderObject.localToGlobal(Offset.zero);
    final Size triggerSize = renderObject.size;
    final double triggerCenterX = topLeft.dx + triggerSize.width / 2;

    left = (triggerCenterX - menuWidth / 2).clamp(
      16.0,
      math.max(16.0, screenSize.width - menuWidth - 16.0),
    );

    final double spaceBelow =
        screenSize.height -
        safePadding.bottom -
        16.0 -
        (topLeft.dy + triggerSize.height + 8.0);
    final double spaceAbove = topLeft.dy - safePadding.top - 16.0 - 8.0;

    if (spaceBelow < 220.0 && spaceAbove > spaceBelow) {
      openUpwards = true;
      top = null;
      bottom = screenSize.height - topLeft.dy + 8.0;
    } else {
      top = topLeft.dy + triggerSize.height + 8.0;
    }

    final double normX = menuWidth > 0
        ? (((triggerCenterX - left) / menuWidth) * 2 - 1).clamp(-0.9, 0.9)
        : 0.0;
    scaleAlignment = Alignment(normX, openUpwards ? 1.0 : -1.0);
  }

  final double availableHeight = openUpwards
      ? math.max(
          180.0,
          (screenSize.height - (bottom ?? 0.0)) - safePadding.top - 16.0,
        )
      : math.max(
          180.0,
          screenSize.height - (top ?? 0.0) - safePadding.bottom - 16.0,
        );

  return showGeneralDialog<void>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: 'Dismiss child selector',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final double blurSigma = 7.0 * curved.value;

      return Stack(
        children: [
          // Blurred, subtly blue-tinted backdrop
          Positioned.fill(
            child: FadeTransition(
              opacity: curved,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: Container(
                    color: const Color(0xFF0037B1).withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
          ),

          // Anchored iOS Glassmorphic Popover Card
          Positioned(
            left: left,
            top: top,
            bottom: bottom,
            width: menuWidth,
            child: FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                alignment: scaleAlignment,
                scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    constraints: BoxConstraints(maxHeight: availableHeight),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0037B1).withValues(alpha: 0.18),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: dialogContext.isDarkMode
                                  ? [
                                      AppDarkColors.surface.withValues(
                                        alpha: 0.94,
                                      ),
                                      AppDarkColors.surfaceSecondary.withValues(
                                        alpha: 0.90,
                                      ),
                                      AppDarkColors.surfaceElevated.withValues(
                                        alpha: 0.92,
                                      ),
                                    ]
                                  : [
                                      const Color(
                                        0xFFF0F6FF,
                                      ).withValues(alpha: 0.90),
                                      const Color(
                                        0xFFDBEAFE,
                                      ).withValues(alpha: 0.78),
                                      const Color(
                                        0xFFE0ECFF,
                                      ).withValues(alpha: 0.86),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: dialogContext.isDarkMode
                                  ? AppDarkColors.border
                                  : Colors.white.withValues(alpha: 0.88),
                              width: 1.3,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  20,
                                  showCloseButton ? 12 : 16,
                                  showCloseButton ? 10 : 20,
                                  12,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      title,
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        color: dialogContext.themed(
                                          const Color(0xFF0F172A),
                                          AppDarkColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (showCloseButton)
                                      IconButton(
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 20,
                                          color: dialogContext.themed(
                                            const Color(0xFF475569),
                                            AppDarkColors.textSecondary,
                                          ),
                                        ),
                                        onPressed: () =>
                                            Navigator.of(dialogContext).pop(),
                                        splashRadius: 18,
                                      ),
                                  ],
                                ),
                              ),
                              Divider(
                                height: 1,
                                color: dialogContext.isDarkMode
                                    ? AppDarkColors.border
                                    : const Color(
                                        0xFF0037B1,
                                      ).withValues(alpha: 0.12),
                              ),
                              Flexible(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: contentBuilder(dialogContext),
                                ),
                              ),
                              if (footerBuilder != null) ...[
                                Divider(
                                  height: 1,
                                  color: dialogContext.isDarkMode
                                      ? AppDarkColors.border
                                      : const Color(
                                          0xFF0037B1,
                                        ).withValues(alpha: 0.12),
                                ),
                                footerBuilder(dialogContext),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Frosted child row used inside [showGlassChildPopoverMenu].
class GlassChildOptionTile extends StatelessWidget {
  const GlassChildOptionTile({
    super.key,
    this.tileKey,
    required this.title,
    this.subtitle,
    required this.initialText,
    this.avatarUrl,
    required this.isSelected,
    required this.onTap,
  });

  final Key? tileKey;
  final String title;
  final String? subtitle;
  final String initialText;
  final String? avatarUrl;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: tileKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? context
                        .themed(const Color(0xFF0037B1), AppDarkColors.primary)
                        .withValues(alpha: context.isDarkMode ? 0.24 : 0.13)
                  : context.themed(
                      Colors.white.withValues(alpha: 0.45),
                      AppDarkColors.surfaceSecondary.withValues(alpha: 0.72),
                    ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? context
                          .themed(
                            const Color(0xFF0037B1),
                            AppDarkColors.primaryForeground,
                          )
                          .withValues(alpha: context.isDarkMode ? 0.45 : 0.30)
                    : context.themed(
                        Colors.white.withValues(alpha: 0.65),
                        AppDarkColors.border,
                      ),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.themed(
                            const Color(0xFF0037B1),
                            AppDarkColors.primary,
                          )
                        : context
                              .themed(
                                const Color(0xFF0037B1),
                                AppDarkColors.primaryForeground,
                              )
                              .withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: avatarUrl != null && avatarUrl!.isNotEmpty
                      ? Image.network(
                          avatarUrl!,
                          fit: BoxFit.cover,
                          width: 40,
                          height: 40,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildInitials(context),
                        )
                      : _buildInitials(context),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 15.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isSelected
                              ? context.themed(
                                  const Color(0xFF0037B1),
                                  AppDarkColors.primaryForeground,
                                )
                              : context.themed(
                                  const Color(0xFF0F172A),
                                  AppDarkColors.textPrimary,
                                ),
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: context.themed(
                              const Color(0xFF475569),
                              AppDarkColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 10),
                  Icon(
                    Icons.check_circle_rounded,
                    color: context.themed(
                      const Color(0xFF0037B1),
                      AppDarkColors.primaryForeground,
                    ),
                    size: 22,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitials(BuildContext context) {
    return Text(
      initialText,
      style: GoogleFonts.hankenGrotesk(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: isSelected
            ? Colors.white
            : context.themed(
                const Color(0xFF0037B1),
                AppDarkColors.primaryForeground,
              ),
      ),
    );
  }
}
