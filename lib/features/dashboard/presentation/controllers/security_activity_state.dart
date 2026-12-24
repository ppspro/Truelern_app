import 'package:flutter/foundation.dart';

import '../../domain/entities/security_activity_entity.dart';

@immutable
sealed class SecurityActivityState {
  const SecurityActivityState();
}

class SecurityActivityInitial extends SecurityActivityState {
  const SecurityActivityInitial();
}

class SecurityActivityLoading extends SecurityActivityState {
  const SecurityActivityLoading();
}

class SecurityActivityLoaded extends SecurityActivityState {
  const SecurityActivityLoaded({
    required this.activities,
    this.selectedFilter = 'All',
  });

  final List<SecurityActivityEntity> activities;
  final String selectedFilter;

  static bool _isNoiseEntry(SecurityActivityEntity a) {
    final action = a.action.trim().toLowerCase();
    // Hide raw HTTP API trace logs and page-view analytics from parents.
    if (action.startsWith('get /api/') ||
        action.startsWith('post /api/auth/refresh') ||
        action.startsWith('get /api/parent/') ||
        action == 'page viewed' ||
        action == 'page_view' ||
        action == 'page view') {
      return true;
    }
    return false;
  }

  List<SecurityActivityEntity> get filteredActivities {
    final meaningful = activities.where((a) => !_isNoiseEntry(a)).toList();
    switch (selectedFilter.toLowerCase()) {
      case 'logins':
        return meaningful
            .where(
              (a) =>
                  a.action.toUpperCase().contains('LOGIN') ||
                  a.action.toUpperCase().contains('LOGOUT') ||
                  a.action.toUpperCase().contains('AUTH'),
            )
            .toList();
      case 'devices':
        return meaningful
            .where(
              (a) =>
                  a.action.toUpperCase().contains('DEVICE') ||
                  a.action.toUpperCase().contains('SESSION') ||
                  a.action.toUpperCase().contains('REVOKE'),
            )
            .toList();
      case 'security':
        return meaningful
            .where(
              (a) =>
                  a.action.toUpperCase().contains('PASSWORD') ||
                  a.action.toUpperCase().contains('TOKEN') ||
                  a.action.toUpperCase().contains('KEY') ||
                  a.action.toUpperCase().contains('SECURITY') ||
                  a.action.toUpperCase().contains('PROFILE'),
            )
            .toList();
      case 'all':
      default:
        return meaningful;
    }
  }

  SecurityActivityLoaded copyWith({
    List<SecurityActivityEntity>? activities,
    String? selectedFilter,
  }) {
    return SecurityActivityLoaded(
      activities: activities ?? this.activities,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class SecurityActivityError extends SecurityActivityState {
  const SecurityActivityError({required this.message});

  final String message;
}
