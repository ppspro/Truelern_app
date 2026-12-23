import 'package:flutter/material.dart';

import '../../../../core/widgets/glass_child_selector.dart';
import '../../../dashboard/domain/entities/child_entity.dart';

/// Centered Student Selector pill button with Modern iOS Blue-Tinted
/// Glassmorphic trigger and anchored frosted popover menu.
class ClassesStudentSelector extends StatelessWidget {
  const ClassesStudentSelector({
    super.key,
    required this.activeChild,
    required this.children,
    required this.onChildSelected,
  });

  final ChildEntity activeChild;
  final List<ChildEntity> children;
  final ValueChanged<String> onChildSelected;

  @override
  Widget build(BuildContext context) {
    final initial = activeChild.firstName.isNotEmpty
        ? activeChild.firstName[0].toUpperCase()
        : 'S';
    final displayName = activeChild.firstName.isNotEmpty
        ? activeChild.firstName
        : 'Student';
    final fallbackAsset =
        activeChild.avatar == null &&
            activeChild.firstName.toLowerCase() == 'alex'
        ? 'assets/images/avatar_mia.png'
        : null;

    return Center(
      child: Builder(
        builder: (pillContext) {
          return GlassChildSelectorPill(
            pillKey: const Key('classes_student_selector_button'),
            label: displayName,
            initialText: initial,
            avatarUrl: activeChild.avatar,
            fallbackAsset: fallbackAsset,
            showDropdownIcon: children.length > 1,
            onTap: children.length > 1
                ? () => _showChildSwitchMenu(pillContext)
                : null,
          );
        },
      ),
    );
  }

  void _showChildSwitchMenu(BuildContext anchorContext) {
    showGlassChildPopoverMenu(
      anchorContext: anchorContext,
      title: 'Select Student',
      contentBuilder: (dialogContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: children.map((c) {
            final isCurrent = c.studentId == activeChild.studentId;
            final childInitial = c.firstName.isNotEmpty
                ? c.firstName[0].toUpperCase()
                : 'S';
            return GlassChildOptionTile(
              title: c.displayName,
              subtitle: c.grade,
              initialText: childInitial,
              avatarUrl: c.avatar,
              isSelected: isCurrent,
              onTap: () {
                Navigator.of(dialogContext).pop();
                onChildSelected(c.studentId);
              },
            );
          }).toList(),
        );
      },
    );
  }
}
