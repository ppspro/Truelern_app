import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/services/app_locale_timezone.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/services/notification_permission_service.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/controllers/auth_state.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/entities/child_entity.dart';
import '../widgets/add_child_bottom_sheet.dart';
import '../widgets/bento_snapshot_grid.dart';
import '../widgets/child_enrollment_status_card.dart';
import '../widgets/child_selector_row.dart';
import '../widgets/dashboard_skeleton.dart';
import '../widgets/featured_class_card.dart';
import '../widgets/my_learning_section.dart';
import '../controllers/children_controller.dart';
import '../controllers/children_state.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/dashboard_state.dart';
import '../controllers/parent_profile_controller.dart';
import '../../../classes/domain/entities/class_entity.dart';
import '../../../classes/presentation/controllers/classes_controller.dart';
import '../../../classes/presentation/screens/parent_classes_screen.dart';
import '../../domain/entities/demo_booking_entity.dart';

/// Read-only lookup of a child's pre-enrollment status via
/// GET /api/parent/status?studentId={id}. Returns null on error so offline
/// views and isolated widget tests preserve default FeaturedClassCard behavior.
final parentChildStatusProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, studentId) async {
      if (studentId.isEmpty) return null;
      try {
        final status = await ref
            .read(authRepositoryProvider)
            .getParentStatus(studentId: studentId);

        // The state machine can briefly move to STATE_3 immediately after a
        // booking is created. The scheduled demo record is authoritative for
        // whether the child may still join. Never show "Demo completed" while
        // the confirmed session is in the future or currently in progress.
        Map<String, dynamic>? demo;
        try {
          demo = await ref
              .read(authRepositoryProvider)
              .getParentDemo(studentId: studentId);
        } catch (_) {
          // The status endpoint remains usable if this optional reconciliation
          // probe is unavailable for an account or during a brief outage.
          return status;
        }
        if (demo != null) {
          final rawDemo = demo['demo'] is Map<String, dynamic>
              ? demo['demo'] as Map<String, dynamic>
              : demo['demoSession'] is Map<String, dynamic>
              ? demo['demoSession'] as Map<String, dynamic>
              : demo;
          final hasSchedule =
              rawDemo['scheduledStart'] != null ||
              rawDemo['startDateTime'] != null ||
              rawDemo['scheduledTime'] != null;
          if (hasSchedule) {
            final booking = DemoBookingEntity.fromJson(rawDemo);
            final bookingStatus = booking.status.trim().toLowerCase();
            final isCancelled =
                bookingStatus == 'cancelled' || bookingStatus == 'canceled';
            final isCompleted = bookingStatus == 'completed';
            final isExplicitlyMissed =
                bookingStatus == 'missed' ||
                bookingStatus == 'no_show' ||
                bookingStatus == 'no-show' ||
                bookingStatus == 'expired';
            final stateCode = status?['state']?.toString().toUpperCase();
            final action = status?['action']?.toString().toLowerCase();

            // Never override an approved/active enrollment (STATE_4 / STATE_5 / payment).
            if (stateCode == 'STATE_4' ||
                stateCode == 'STATE_5' ||
                action == 'payment' ||
                action == 'dashboard') {
              return status;
            }

            final normalized = <String, dynamic>{...?status};
            normalized['scheduledStart'] = booking.startDateTime
                .toIso8601String();
            normalized['scheduledEnd'] = booking.eligibility.effectiveEndTime
                .toIso8601String();

            if (isCancelled) {
              normalized['state'] = 'STATE_2';
              normalized['action'] = 'rebook_demo';
              normalized['demoStatus'] = 'cancelled';
              return normalized;
            }
            if (isCompleted) {
              normalized['state'] = 'STATE_3';
              normalized['action'] = 'waiting_review';
              normalized['demoStatus'] = 'completed';
              return normalized;
            }
            if (isExplicitlyMissed || booking.isExpired()) {
              // Scheduled demo ended without being marked completed (student did not attend).
              normalized['state'] = 'STATE_2';
              normalized['action'] = 'rebook_demo';
              normalized['demoStatus'] = 'missed';
              return normalized;
            }

            normalized['state'] = 'STATE_2';
            normalized['action'] = 'join_demo';
            normalized['demoStatus'] = 'scheduled';
            normalized['demoId'] = booking.bookingId;
            normalized['courseName'] = booking.courseName;
            normalized['teacherName'] = booking.teacherName ?? '';
            normalized['canJoinDemo'] = booking.canEnterDemoClass();
            normalized['demoBooking'] = booking;
            return normalized;
          }
        }
        return status;
      } catch (_) {
        return null;
      }
    });

/// Student Dashboard Screen (Parent Experience).
///
/// Figma Source of Truth: Parent(full app)_TreLern, Frame 76:3476.
///
/// Integrated with real backend APIs:
/// - GET /api/parent/children (linked wards)
/// - GET /api/parent/children/{childStudentId}/dashboard (attendance, live classes, batches, assignments)
class ParentDashboardScreen extends ConsumerStatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  bool _isRefreshing = false;
  final Map<String, Map<String, dynamic>> _childStatusCache = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Permission/token registration must never delay dashboard data loading.
      unawaited(_initializeNotificationsInBackground());
      final authState = ref.read(authControllerProvider);
      String? role = authState is Authenticated ? authState.user?.role : null;
      if (role == null) {
        final token = await ref.read(secureStorageProvider).getAccessToken();
        if (token != null) {
          role = AuthController.decodeJwt(token)?['role'] as String?;
        }
      }
      final isStudent = (role ?? '').toLowerCase() == 'student';

      if (isStudent) {
        ref.read(dashboardControllerProvider.notifier).loadStudentDashboard();
      } else {
        ref.read(childrenControllerProvider.notifier).loadChildren();
        ref.read(parentProfileControllerProvider.notifier).loadProfile();
      }
    });
  }

  Future<void> _initializeNotificationsInBackground() async {
    await NotificationPermissionService.requestForDevice();
    if (!mounted) return;
    await PushNotificationService.initializeAndRegister(
      ref.read(apiClientProvider),
    );
  }

  Future<void> _onRefresh() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final authState = ref.read(authControllerProvider);
      String? role = authState is Authenticated ? authState.user?.role : null;
      if (role == null) {
        final token = await ref.read(secureStorageProvider).getAccessToken();
        if (token != null) {
          role = AuthController.decodeJwt(token)?['role'] as String?;
        }
      }
      final isStudent = (role ?? '').toLowerCase() == 'student';

      if (isStudent) {
        await ref
            .read(dashboardControllerProvider.notifier)
            .loadStudentDashboard(isRefresh: true);
      } else {
        // Concurrently refresh linked children and parent profile
        await Future.wait([
          ref
              .read(childrenControllerProvider.notifier)
              .loadChildren(isRefresh: true),
          ref
              .read(parentProfileControllerProvider.notifier)
              .loadProfile(refresh: true),
        ]);

        final childrenState = ref.read(childrenControllerProvider);
        final activeId = childrenState is ChildrenLoaded
            ? childrenState.activeChildId
            : null;
        if (activeId != null) {
          _childStatusCache.remove(activeId);
          ref.invalidate(parentChildStatusProvider(activeId));
          await ref
              .read(dashboardControllerProvider.notifier)
              .loadDashboard(childStudentId: activeId, isRefresh: true);
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to refresh dashboard. Please check your connection.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      _isRefreshing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final userRole = authState is Authenticated ? authState.user?.role : null;
    final isStudent = (userRole ?? '').toLowerCase() == 'student';

    // Only listen for children state updates in Parent mode
    if (!isStudent) {
      ref.listen<ChildrenState>(childrenControllerProvider, (prev, next) {
        if (next is ChildrenLoaded) {
          if (next.activeChildId != null) {
            final prevChildId = prev is ChildrenLoaded
                ? prev.activeChildId
                : null;
            if (prevChildId != next.activeChildId) {
              ref
                  .read(dashboardControllerProvider.notifier)
                  .loadDashboard(childStudentId: next.activeChildId);
            }
          } else {
            // No active child (e.g. Account has 0 children) -> clear dashboard
            ref
                .read(dashboardControllerProvider.notifier)
                .loadDashboard(childStudentId: null);
          }
        } else if (next is ChildrenInitial || next is ChildrenLoading) {
          // If children are resetting or loading fresh (e.g. account switch),
          // ensure dashboard does not show stale data from previous account
          ref.read(dashboardControllerProvider.notifier).reset();
        }
      });
    }

    final childrenState = ref.watch(childrenControllerProvider);
    final dashboardState = ref.watch(dashboardControllerProvider);

    // Determine loading states cleanly without parallel state systems
    final isChildrenLoading =
        !isStudent &&
        (childrenState is ChildrenInitial || childrenState is ChildrenLoading);

    final bool isDashboardLoading;
    if (isStudent) {
      isDashboardLoading =
          dashboardState is DashboardInitial ||
          dashboardState is DashboardLoading;
    } else {
      if (isChildrenLoading) {
        isDashboardLoading = true;
      } else if (childrenState is ChildrenLoaded) {
        if (childrenState.children.isEmpty) {
          isDashboardLoading = false;
        } else if (childrenState.activeChildId != null) {
          if (dashboardState is DashboardInitial ||
              dashboardState is DashboardLoading) {
            isDashboardLoading = true;
          } else if (dashboardState is DashboardLoaded) {
            // If active child has switched and dashboard has not resolved for the new child
            isDashboardLoading =
                dashboardState.childStudentId != childrenState.activeChildId;
          } else {
            isDashboardLoading = false;
          }
        } else {
          isDashboardLoading = false;
        }
      } else {
        isDashboardLoading = false;
      }
    }

    // Resolve active child and child list (only relevant in Parent mode)
    final List<ChildEntity> displayChildren;
    final ChildEntity? activeChild;

    if (!isStudent && childrenState is ChildrenLoaded) {
      displayChildren = childrenState.children;
      activeChild =
          childrenState.activeChild ??
          (displayChildren.isNotEmpty ? displayChildren.first : null);
    } else {
      displayChildren = const [];
      activeChild = null;
    }

    // Resolve dashboard entity from state
    final DashboardEntity dashboard;
    if (dashboardState is DashboardLoaded) {
      if (isStudent) {
        dashboard = dashboardState.dashboard;
      } else if (activeChild == null ||
          dashboardState.childStudentId == activeChild.studentId) {
        dashboard = dashboardState.dashboard;
      } else {
        dashboard = const DashboardEntity();
      }
    } else {
      dashboard = const DashboardEntity();
    }

    final featured = dashboard.featuredClass;
    // Date verification: "TODAY'S CLASS" must strictly belong to current local calendar date
    final ClassEntity? todayClass;
    if (featured != null) {
      final start = featured.scheduledStartTime;
      if (start != null) {
        final localStart = start.toLocal();
        final now = ref.watch(currentDeviceDateProvider);
        final isToday =
            localStart.year == now.year &&
            localStart.month == now.month &&
            localStart.day == now.day;
        final isNotTerminal =
            !featured.isCancelled &&
            (!featured.isCompletedAt(now) || featured.isUpcomingAt(now));
        todayClass = (isToday && isNotTerminal) ? featured : null;
      } else {
        // Fallback for test mocks without scheduledStartTime
        todayClass = featured;
      }
    } else {
      todayClass = null;
    }

    final upcomingClass = todayClass;
    final activeTopic =
        dashboard.activeTopic ??
        (dashboard.enrolledBatches.isNotEmpty
            ? dashboard.enrolledBatches.first.batchName
            : 'Curriculum');

    final String greetingName;
    if (isStudent) {
      greetingName =
          dashboard.studentName ??
          (authState is Authenticated ? authState.user?.name : null) ??
          '';
    } else {
      greetingName = activeChild?.firstName ?? '';
    }

    // Keep the student-specific dashboard greeting from the reference app.
    // The name remains API-driven through the active child selection.
    final lang = ref.watch(appLocaleProvider).languageCode;
    final greetingText = greetingName.isNotEmpty
        ? AppStrings.tr(
            'adventure_greeting',
            lang,
          ).replaceAll('{name}', greetingName)
        : AppStrings.tr('adventure_welcome', lang);

    final shouldCheckChildStatus =
        !isStudent &&
        !isDashboardLoading &&
        activeChild != null &&
        upcomingClass == null;
    final statusAsync = shouldCheckChildStatus
        ? ref.watch(parentChildStatusProvider(activeChild.studentId))
        : null;
    final resolvedStatusMap = statusAsync?.asData?.value;
    if (resolvedStatusMap != null && activeChild != null) {
      _childStatusCache[activeChild.studentId] = resolvedStatusMap;
    }
    final childStatusMap = activeChild != null
        ? (resolvedStatusMap ?? _childStatusCache[activeChild.studentId])
        : null;
    final isStatusLoading =
        shouldCheckChildStatus &&
        childStatusMap == null &&
        (statusAsync?.isLoading ?? false) &&
        dashboard.enrolledBatches.isEmpty;

    return Scaffold(
      key: const Key('parent_dashboard_screen'),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.themedColors(const [
              Color(0xFFF3E8FF),
              Color(0xFFE0F2FE),
              Color(0xFFFFFFFF),
            ], AppDarkColors.canvasGradient),
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header — Figma Node 76:3501
              _buildTopAppBar(context),

              // Child Selector — Figma Node 76:3579 (Parent only)
              if (!isStudent)
                if (isChildrenLoading)
                  const ChildSelectorSkeleton()
                else
                  ChildSelectorRow(
                    children: displayChildren,
                    activeChildId: activeChild?.studentId,
                    onAddChild: () => showAddChildModal(context),
                    onSelectChild: (childId) async {
                      ref
                          .read(childrenControllerProvider.notifier)
                          .setActiveChild(childId);

                      // If child is not enrolled in classes, check their onboarding / demo status
                      try {
                        final statusMap = await ref
                            .read(authRepositoryProvider)
                            .getParentStatus(studentId: childId);
                        if (!context.mounted) return;
                        if (statusMap != null) {
                          setState(() {
                            _childStatusCache[childId] = statusMap;
                          });
                        }
                        final stateCode = statusMap?['state']
                            ?.toString()
                            .toUpperCase();
                        final action = statusMap?['action']
                            ?.toString()
                            .toLowerCase();

                        if (stateCode == 'STATE_4' || action == 'payment') {
                          await _pushAndRefresh(
                            context,
                            AppRoutePaths.parentInvoices,
                            childId,
                          );
                        } else if (stateCode == 'STATE_3') {
                          await _pushAndRefresh(
                            context,
                            AppRoutePaths.demoWaitingForAdmin,
                            childId,
                          );
                        } else if (stateCode == 'STATE_2' ||
                            action == 'schedule_demo' ||
                            action == 'join_demo') {
                          await _pushAndRefresh(
                            context,
                            AppRoutePaths.demoBookingDashboard,
                            childId,
                          );
                        } else if (stateCode == 'STATE_1') {
                          await _pushAndRefresh(
                            context,
                            AppRoutePaths.onboardingInterests,
                            childId,
                          );
                        }
                      } catch (_) {}
                    },
                  ),

              // Error banner if children or dashboard encountered an error
              if ((!isStudent && childrenState is ChildrenError) ||
                  dashboardState is DashboardError)
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFFEE2E2),
                      AppDarkColors.errorBg,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: context.themed(
                        const Color(0xFFF87171),
                        AppDarkColors.error,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: context.themed(
                          const Color(0xFFB91C1C),
                          AppDarkColors.error,
                        ),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          (!isStudent && childrenState is ChildrenError)
                              ? childrenState.message
                              : (dashboardState as DashboardError).message,
                          style: AppTypography.bodySmall.copyWith(
                            color: context.themed(
                              const Color(0xFFB91C1C),
                              AppDarkColors.error,
                            ),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: _onRefresh,
                        child: Text(
                          'Retry',
                          style: AppTypography.labelLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.themed(
                              const Color(0xFF0037B1),
                              AppDarkColors.primaryForeground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Scrollable body
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  color: context.themed(
                    const Color(0xFF1E4ED8),
                    AppDarkColors.primaryForeground,
                  ),
                  backgroundColor: context.appColors.surface,
                  child: isDashboardLoading
                      ? const ParentDashboardSkeleton()
                      : SingleChildScrollView(
                          key: const Key('dashboard_scroll_view'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 768),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Greeting — Figma Node 76:3511
                                  Text(
                                    greetingText,
                                    style: AppTypography.displayLarge.copyWith(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.5,
                                      color: context.themed(
                                        const Color(0xFF1A1B23),
                                        AppDarkColors.textPrimary,
                                      ),
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Featured Class Card or Unenrolled Child Status Card
                                  FadeRiseReveal(
                                    delay: const Duration(milliseconds: 40),
                                    child: _buildPrimaryDashboardCard(
                                    context,
                                    activeChild: activeChild,
                                    upcomingClass: upcomingClass,
                                    childStatusMap: childStatusMap,
                                      isStatusLoading: isStatusLoading,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // My Learning Section — Figma Node 76:3530
                                  FadeRiseReveal(
                                    delay: const Duration(milliseconds: 90),
                                    child: MyLearningSection(
                                      enrolledBatches: dashboard.enrolledBatches,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Bento Snapshot Grid — Figma Node 76:3646
                                  FadeRiseReveal(
                                    delay: const Duration(milliseconds: 140),
                                    child: BentoSnapshotGrid(
                                      dashboard: dashboard,
                                      activeTopic: activeTopic,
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

  Future<void> _pushAndRefresh(
    BuildContext context,
    String route,
    String childId,
  ) async {
    try {
      await context.push(route);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    ref.invalidate(parentChildStatusProvider(childId));
    ref
        .read(dashboardControllerProvider.notifier)
        .loadDashboard(childStudentId: childId, isRefresh: true);
  }

  Widget _buildPrimaryDashboardCard(
    BuildContext context, {
    required ChildEntity? activeChild,
    required ClassEntity? upcomingClass,
    required Map<String, dynamic>? childStatusMap,
    required bool isStatusLoading,
  }) {
    if (isStatusLoading) {
      return Container(
        width: double.infinity,
        height: 168,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.themed(Colors.white, AppDarkColors.surface),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: context.themed(
                const Color(0xFF1E4ED8),
                AppDarkColors.primaryForeground,
              ),
            ),
          ),
        ),
      );
    }

    if (childStatusMap != null &&
        upcomingClass == null &&
        activeChild != null) {
      final stateCode = childStatusMap['state']?.toString().toUpperCase();
      final action = childStatusMap['action']?.toString().toLowerCase();
      final demoStatus =
          childStatusMap['demoStatus']?.toString().toLowerCase() ?? '';
      final description =
          childStatusMap['description']?.toString().toLowerCase() ?? '';

      if (demoStatus == 'cancelled') {
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.demoCancelled,
          childFirstName: activeChild.firstName,
          onActionTap: () => _pushAndRefresh(
            context,
            AppRoutePaths.demoBookingDashboard,
            activeChild.studentId,
          ),
        );
      }
      if (demoStatus == 'missed' || action == 'rebook_demo') {
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.demoMissed,
          childFirstName: activeChild.firstName,
          onActionTap: () => _pushAndRefresh(
            context,
            AppRoutePaths.demoBookingDashboard,
            activeChild.studentId,
          ),
        );
      }
      if (stateCode == 'STATE_3' &&
          (demoStatus == 'completed' ||
              (description.contains('completed') &&
                  !description.contains('scheduled')))) {
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.waitingForAdmin,
          childFirstName: activeChild.firstName,
          onActionTap: () => _pushAndRefresh(
            context,
            AppRoutePaths.demoWaitingForAdmin,
            activeChild.studentId,
          ),
        );
      }
      if (stateCode == 'STATE_4' || action == 'payment') {
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.paymentPending,
          childFirstName: activeChild.firstName,
          onActionTap: () => _pushAndRefresh(
            context,
            AppRoutePaths.parentInvoices,
            activeChild.studentId,
          ),
        );
      }
      if (demoStatus == 'scheduled' && childStatusMap['demoBooking'] != null) {
        final booking = childStatusMap['demoBooking'] as DemoBookingEntity;
        final canJoin = childStatusMap['canJoinDemo'] == true;
        final teacher = (childStatusMap['teacherName']?.toString() ?? '').trim();
        final summaryParts = <String>[
          if (booking.courseName.trim().isNotEmpty) booking.courseName.trim(),
          booking.formattedDateTime,
          if (teacher.isNotEmpty) 'Teacher: $teacher',
        ];
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.demoBooked,
          childFirstName: activeChild.firstName,
          demoSummary: summaryParts.join(' • '),
          canJoinDemo: canJoin,
          onActionTap: () async {
            try {
              await context.push(
                canJoin
                    ? AppRoutePaths.demoClassPreJoin
                    : AppRoutePaths.demoClassWaiting,
                extra: booking,
              );
            } catch (_) {
              return;
            }
            if (!mounted) return;
            ref.invalidate(parentChildStatusProvider(activeChild.studentId));
            ref
                .read(dashboardControllerProvider.notifier)
                .loadDashboard(
                  childStudentId: activeChild.studentId,
                  isRefresh: true,
                );
          },
        );
      }
      if (stateCode == 'STATE_1' ||
          stateCode == 'STATE_2' ||
          stateCode == 'STATE_3' ||
          action == 'schedule_demo' ||
          action == 'join_demo') {
        final targetRoute = stateCode == 'STATE_1'
            ? AppRoutePaths.onboardingInterests
            : AppRoutePaths.demoBookingDashboard;
        return ChildEnrollmentStatusCard(
          stage: ChildPreEnrollmentStage.demoPending,
          childFirstName: activeChild.firstName,
          onActionTap: () =>
              _pushAndRefresh(context, targetRoute, activeChild.studentId),
        );
      }
    }

    return FeaturedClassCard(
      upcomingClass: upcomingClass,
      onViewClass: () {
        if (activeChild?.studentId != null) {
          ref
              .read(classesControllerProvider.notifier)
              .loadClasses(childStudentId: activeChild!.studentId);
        }
        try {
          context.go('/parent/classes');
        } catch (_) {
          // Fallback for tests outside GoRouter
        }
      },
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Hamburger Menu — Node 76:3502
          IconButton(
            key: const Key('dashboard_menu_button'),
            icon: Icon(
              Icons.menu_rounded,
              color: context.themed(
                const Color(0xFF1A1B23),
                AppDarkColors.textPrimary,
              ),
              size: 24,
            ),
            onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
            tooltip: 'Menu',
          ),

          // TrueLern Wordmark Title (optically centered against adjacent icons)
          Transform.translate(
            offset: const Offset(0, -3),
            child: Image.asset(
              'assets/images/truelern_typography.png',
              key: const Key('dashboard_brand_wordmark'),
              height: 26,
              color: context.isDarkMode ? AppDarkColors.textPrimary : null,
              fit: BoxFit.contain,
              semanticLabel: 'TrueLern',
            ),
          ),

          // Notification Bell — Node 76:3507
          IconButton(
            key: const Key('dashboard_bell_button'),
            icon: Icon(
              Icons.notifications_none_rounded,
              color: context.themed(
                const Color(0xFF1E4ED8),
                AppDarkColors.primaryForeground,
              ),
              size: 24,
            ),
            onPressed: () => context.push(AppRoutePaths.notifications),
            tooltip: 'Notifications',
          ),
        ],
      ),
    );
  }
}
