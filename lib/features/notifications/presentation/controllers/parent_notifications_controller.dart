import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/network/api_client.dart';
import '../../../dashboard/domain/entities/child_entity.dart';
import '../../../dashboard/presentation/controllers/children_controller.dart';
import '../../../dashboard/presentation/controllers/children_state.dart';
import '../../data/repositories/parent_notifications_repository_impl.dart';
import '../../domain/entities/parent_notification_entity.dart';
import '../../domain/repositories/parent_notifications_repository.dart';
import 'parent_notifications_state.dart';

/// Controller managing parent notifications from GET /api/parent/notifications.
///
/// Shows ALL backend notifications for the authenticated parent account
/// (including instructor messages, counselling updates, class alerts, and
/// assignments). Removed/dismissed notifications are persisted locally so they
/// do not reappear on refresh or restart, and DELETE /api/parent/notifications
/// is called when available on the backend.
class ParentNotificationsController extends Notifier<ParentNotificationsState> {
  static const String _dismissedStorageKey =
      'truelern_dismissed_notification_ids';

  late final ParentNotificationsRepository _repository;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  int _requestToken = 0;
  String? _currentChildStudentId;
  Set<String>? _dismissedIds;
  List<ParentNotificationItemEntity> _latestAllItems = const [];

  @override
  ParentNotificationsState build() {
    _repository = ref.watch(parentNotificationsRepositoryProvider);
    return const ParentNotificationsInitial();
  }

  Future<Set<String>> _loadDismissedIds() async {
    if (_dismissedIds != null) return _dismissedIds!;
    try {
      final raw = await _storage.read(key: _dismissedStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _dismissedIds = decoded.map((e) => e.toString()).toSet();
          return _dismissedIds!;
        }
      }
    } catch (_) {}
    _dismissedIds = <String>{};
    return _dismissedIds!;
  }

  Future<void> _saveDismissedIds(Set<String> ids) async {
    _dismissedIds = ids;
    try {
      await _storage.write(
        key: _dismissedStorageKey,
        value: jsonEncode(ids.toList()),
      );
    } catch (_) {}
  }

  /// Resets in-memory state on logout or account switching.
  void reset() {
    _requestToken++;
    _currentChildStudentId = null;
    _latestAllItems = const [];
    _dismissedIds = null;
    state = const ParentNotificationsInitial();
  }

  /// Loads all backend notifications for the authenticated parent account.
  Future<void> loadNotifications({
    ChildEntity? activeChild,
    List<ChildEntity> allChildren = const [],
    bool isRefresh = false,
  }) async {
    ChildEntity? effectiveChild = activeChild;
    if (effectiveChild == null) {
      final childrenState = ref.read(childrenControllerProvider);
      if (childrenState is ChildrenLoaded) {
        effectiveChild = childrenState.activeChild;
      }
    }

    final targetChildId = effectiveChild?.studentId;
    final current = state;
    final currentTab = current is ParentNotificationsLoaded
        ? current.selectedTab
        : 'All';

    if (!isRefresh &&
        current is ParentNotificationsLoaded &&
        _latestAllItems.isNotEmpty &&
        current.childStudentId == targetChildId) {
      return;
    }

    final token = ++_requestToken;
    _currentChildStudentId = targetChildId;

    if (!isRefresh || current is! ParentNotificationsLoaded) {
      state = ParentNotificationsLoading(childStudentId: targetChildId);
    }

    try {
      final dismissed = await _loadDismissedIds();
      final rawList = await _repository.getNotifications();

      if (token != _requestToken) return;

      _latestAllItems = rawList;
      final visible = rawList
          .where((n) => !dismissed.contains(n.id))
          .toList();

      state = ParentNotificationsLoaded(
        notifications: visible,
        selectedTab: currentTab,
        childStudentId: targetChildId,
      );
    } catch (e) {
      if (token != _requestToken) return;
      final errorMsg = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      state = ParentNotificationsError(
        message: errorMsg,
        childStudentId: _currentChildStudentId,
      );
    }
  }

  void setTab(String tab) {
    final current = state;
    if (current is ParentNotificationsLoaded) {
      state = current.copyWith(selectedTab: tab);
    }
  }

  void markAsRead(String notificationId) {
    final current = state;
    if (current is ParentNotificationsLoaded) {
      final updated = current.notifications.map((n) {
        if (n.id == notificationId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
      state = current.copyWith(notifications: updated);
    }
  }

  /// Permanently removes a single notification locally AND on the backend.
  Future<void> dismissNotification(String notificationId) async {
    final current = state;
    if (current is! ParentNotificationsLoaded) return;

    final updatedVisible = current.notifications
        .where((n) => n.id != notificationId)
        .toList();
    state = current.copyWith(notifications: updatedVisible);

    final dismissed = Set<String>.from(await _loadDismissedIds());
    dismissed.add(notificationId);
    await _saveDismissedIds(dismissed);

    try {
      await ref.read(apiClientProvider).delete<dynamic>(
        '/parent/notifications',
        queryParameters: {'id': notificationId},
      );
    } catch (_) {
      // Local persistence guarantees the removed item will not reappear even
      // while the production server does not yet expose DELETE.
    }
  }

  /// Permanently removes all visible notifications locally AND on the backend.
  Future<void> clearAllNotifications() async {
    final current = state;
    if (current is! ParentNotificationsLoaded) return;

    final idsToDismiss = current.notifications.map((n) => n.id).toSet();
    state = current.copyWith(notifications: const []);

    final dismissed = Set<String>.from(await _loadDismissedIds());
    dismissed.addAll(idsToDismiss);
    await _saveDismissedIds(dismissed);

    try {
      await ref.read(apiClientProvider).delete<dynamic>(
        '/parent/notifications',
        queryParameters: {'clearAll': 'true'},
      );
    } catch (_) {
      // Local persistence guarantees cleared items will not reappear.
    }
  }

  void clearCache() {
    _latestAllItems = const [];
  }
}

final parentNotificationsControllerProvider =
    NotifierProvider<ParentNotificationsController, ParentNotificationsState>(
      ParentNotificationsController.new,
    );
