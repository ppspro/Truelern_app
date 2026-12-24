import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../widgets/parent_hamburger_drawer.dart';

/// Parent Shell Screen — persistent bottom navigation with spring-sliding active pill.
class ParentShellScreen extends ConsumerStatefulWidget {
  const ParentShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ParentShellScreen> createState() => _ParentShellScreenState();
}

class _ParentShellScreenState extends ConsumerState<ParentShellScreen> {
  bool _isExitDialogOpen = false;

  static const _tabs = [
    _TabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      key: 'home_tab',
    ),
    _TabItem(
      label: 'My Classes',
      icon: Icons.school_outlined,
      activeIcon: Icons.school_rounded,
      key: 'classes_tab',
    ),
    _TabItem(
      label: 'Assignments',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
      key: 'assignment_tab',
    ),
    _TabItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      key: 'profile_tab',
    ),
  ];

  NavigatorState? _activeBranchNavigator(int index) {
    return switch (index) {
      0 => dashboardNavigatorKey.currentState,
      1 => classesNavigatorKey.currentState,
      2 => assignmentsNavigatorKey.currentState,
      3 => profileNavigatorKey.currentState,
      _ => null,
    };
  }

  void _onTabTapped(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Future<void> _confirmExitApp(BuildContext dialogParentContext) async {
    if (_isExitDialogOpen || !mounted) return;
    _isExitDialogOpen = true;
    try {
      final shouldExit = await showDialog<bool>(
        context: dialogParentContext,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: ctx.themed(Colors.white, AppDarkColors.surface),
          title: Text(
            'Exit TrueLern?',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: ctx.themed(
                const Color(0xFF0F172A),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
          content: Text(
            'Are you sure you want to close the app?',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 14,
              color: ctx.themed(
                const Color(0xFF475569),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1),
                foregroundColor: Colors.white,
              ),
              child: const Text('Exit'),
            ),
          ],
        ),
      );
      if (shouldExit == true) {
        await SystemNavigator.pop();
      }
    } catch (_) {
      // Never trap the user on Home if a route dialog fails unexpectedly.
      await SystemNavigator.pop();
    } finally {
      _isExitDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      key: const Key('parent_shell_screen'),
      backgroundColor: context.themed(
        AppColors.background,
        AppDarkColors.background,
      ),
      appBar: null,
      drawer: ParentHamburgerDrawer(
        onTabSelected: _onTabTapped,
        onLogout: () async {
          await ref.read(authControllerProvider.notifier).logout();
        },
      ),
      body: Builder(
        builder: (scaffoldContext) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            final scaffoldState = Scaffold.maybeOf(scaffoldContext);
            if (scaffoldState?.isDrawerOpen ?? false) {
              scaffoldState!.closeDrawer();
              return;
            }
            final branchNav = _activeBranchNavigator(currentIndex);
            if (branchNav != null && branchNav.canPop()) {
              branchNav.pop();
              return;
            }
            if (currentIndex != 0) {
              _onTabTapped(0);
              return;
            }
            _confirmExitApp(scaffoldContext);
          },
          child: TabFadeThrough(
            activeIndex: currentIndex,
            child: widget.navigationShell,
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(currentIndex),
    );
  }

  Widget _buildBottomNav(int currentIndex) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final lang = ref.watch(appLocaleProvider).languageCode;
    final activePillColor = context.themed(
      const Color(0x180037B1),
      AppDarkColors.primary.withValues(alpha: 0.22),
    );
    final borderColor = context.themed(
      const Color(0xFFE2E8F0),
      AppDarkColors.border,
    );

    return Container(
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
              // Spring-animated sliding active pill (HAVEN-style indicator)
              AnimatedAlign(
                duration: reduce ? Duration.zero : AppMotion.pill,
                curve: AppMotion.spring,
                alignment: Alignment(-1.0 + (currentIndex * (2.0 / (_tabs.length - 1))), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / _tabs.length,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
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
                children: List.generate(_tabs.length, (index) {
                  final tab = _tabs[index];
                  final localizedLabel = switch (index) {
                    0 => AppStrings.tr('home', lang),
                    1 => AppStrings.tr('my_classes', lang),
                    2 => AppStrings.tr('assignments', lang),
                    _ => AppStrings.tr('profile', lang),
                  };
                  final isActive = currentIndex == index;
                  final color = isActive
                      ? context.themed(
                          const Color(0xFF0037B1),
                          AppDarkColors.navActive,
                        )
                      : context.themed(
                          const Color(0xFF64748B),
                          AppDarkColors.navInactive,
                        );

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isActive,
                      label: localizedLabel,
                      child: InkWell(
                        key: Key(tab.key),
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _onTabTapped(index),
                        splashColor:
                            const Color(0xFF0037B1).withValues(alpha: 0.08),
                        highlightColor: Colors.transparent,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: isActive && !reduce ? 1.08 : 1.0,
                              duration: reduce ? Duration.zero : AppMotion.fast,
                              curve: AppMotion.spring,
                              child: Icon(
                                isActive ? tab.activeIcon : tab.icon,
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
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                letterSpacing: isActive ? -0.1 : 0.0,
                                height: 1.2,
                              ),
                              child: Text(
                                localizedLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

/// Tab descriptor model.
class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.key,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String key;
}
