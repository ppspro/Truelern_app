import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';

/// Shared bottom navigation bar for standalone parent routes with a
/// spring-sliding active pill indicator matching [ParentShellScreen].
class ParentBottomNavBar extends StatelessWidget {
  const ParentBottomNavBar({super.key, this.selectedIndex, this.onTabSelected});

  final int? selectedIndex;
  final ValueChanged<int>? onTabSelected;

  static const _items = <_ParentNavItem>[
    _ParentNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      route: AppRoutePaths.parentDashboard,
    ),
    _ParentNavItem(
      label: 'My Classes',
      icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded,
      route: AppRoutePaths.parentClasses,
    ),
    _ParentNavItem(
      label: 'Assignments',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
      route: AppRoutePaths.parentAssignments,
    ),
    _ParentNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      route: AppRoutePaths.parentProfile,
    ),
  ];

  int _routeIndex(BuildContext context) {
    if (selectedIndex != null) {
      return selectedIndex!.clamp(0, _items.length - 1);
    }

    try {
      final path = GoRouterState.of(context).uri.path;
      if (path.startsWith(AppRoutePaths.parentClasses)) return 1;
      if (path.startsWith(AppRoutePaths.parentAssignments)) return 2;
      if (path.startsWith(AppRoutePaths.parentProfile) ||
          path.startsWith(AppRoutePaths.myChildren) ||
          path.startsWith('/parent/security') ||
          path.startsWith(AppRoutePaths.accountSettings) ||
          path.startsWith(AppRoutePaths.parentInvoices) ||
          path.startsWith(AppRoutePaths.parentMessages) ||
          path.startsWith(AppRoutePaths.notifications) ||
          path.startsWith(AppRoutePaths.assessments) ||
          path.startsWith(AppRoutePaths.learningProgress) ||
          path.startsWith(AppRoutePaths.parentCertificates) ||
          path.startsWith(AppRoutePaths.parentCounselor) ||
          path.startsWith(AppRoutePaths.achievements)) {
        return 3;
      }
    } catch (_) {
      // Isolated widget tests may render the bar without a GoRouter.
    }
    return 0;
  }

  void _select(BuildContext context, int index) {
    if (onTabSelected != null) {
      onTabSelected!(index);
      return;
    }
    context.go(_items[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _routeIndex(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final activePillColor = context.themed(
      const Color(0x180037B1),
      AppDarkColors.primary.withValues(alpha: 0.22),
    );
    final borderColor = context.themed(
      const Color(0xFFE2E8F0),
      AppDarkColors.border,
    );

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: context.themed(
              const Color(0xEBFAF8FF),
              AppDarkColors.navBackground,
            ),
            border: Border(top: BorderSide(color: borderColor, width: 0.7)),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: reduce ? Duration.zero : AppMotion.pill,
                      curve: AppMotion.spring,
                      alignment: Alignment(
                        -1.0 + (currentIndex * (2.0 / (_items.length - 1))),
                        0,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 1 / _items.length,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 7,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: activePillColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var index = 0; index < _items.length; index++)
                          Expanded(
                            child: _ParentNavButton(
                              item: _items[index],
                              selected: currentIndex == index,
                              onTap: () => _select(context, index),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ParentNavItem {
  const _ParentNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
}

class _ParentNavButton extends StatelessWidget {
  const _ParentNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _ParentNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final color = selected
        ? context.themed(const Color(0xFF0037B1), AppDarkColors.navActive)
        : context.themed(const Color(0xFF64748B), AppDarkColors.navInactive);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        key: Key('parent_nav_${item.label.toLowerCase().replaceAll(' ', '_')}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        splashColor: const Color(0xFF0037B1).withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected && !reduce ? 1.08 : 1.0,
              duration: reduce ? Duration.zero : AppMotion.fast,
              curve: AppMotion.spring,
              child: Icon(
                selected ? item.activeIcon : item.icon,
                size: 22,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: reduce ? Duration.zero : AppMotion.fast,
              curve: AppMotion.easeOutExpo,
              style: GoogleFonts.hankenGrotesk(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: selected ? -0.1 : 0.0,
                height: 1.2,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
