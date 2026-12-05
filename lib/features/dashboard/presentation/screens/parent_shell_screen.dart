import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../widgets/parent_bottom_nav_bar.dart';
import '../widgets/parent_hamburger_drawer.dart';

/// Parent Shell Screen — persistent bottom navigation + drawer affordance.
///
/// Governance (18-PARENT-FLUTTER-IMPLEMENTATION-BLUEPRINT.md §5.1):
/// Tab 1: /parent/dashboard  → ParentDashboardScreen [IMPLEMENTED]
/// Tab 2: /parent/classes    → Placeholder [NOT YET AUTHORIZED]
/// Tab 3: /parent/assignments → Placeholder [NOT YET AUTHORIZED]
/// Tab 4: /parent/invoices   → Placeholder [NOT YET AUTHORIZED]
/// Tab 5: /parent/profile    → Placeholder [NOT YET AUTHORIZED]
///
/// The Drawer opens but non-dashboard items are non-functional placeholders.
/// Drawer logout IS wired to AuthController.logout().
class ParentShellScreen extends ConsumerStatefulWidget {
  const ParentShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ParentShellScreen> createState() => _ParentShellScreenState();
}

class _ParentShellScreenState extends ConsumerState<ParentShellScreen> {
  void _onTabTapped(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      key: const Key('parent_shell_screen'),
      backgroundColor: AppColors.background,
      appBar: null,
      drawer: ParentHamburgerDrawer(
        onTabSelected: _onTabTapped,
        onLogout: () async {
          await ref.read(authControllerProvider.notifier).logout();
        },
      ),
      body: widget.navigationShell,
      bottomNavigationBar: ParentBottomNavBar(
        selectedIndex: currentIndex,
        onTabSelected: _onTabTapped,
      ),
    );
  }
}
