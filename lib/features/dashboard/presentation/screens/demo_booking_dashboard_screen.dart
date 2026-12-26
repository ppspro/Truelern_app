import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_child_selector.dart';
import '../../../classes/presentation/screens/parent_classes_screen.dart'
    show currentDeviceDateProvider;
import '../../../classes/presentation/widgets/classes_date_navigator.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../domain/entities/child_entity.dart';
import '../../domain/entities/demo_booking_entity.dart';
import '../../domain/entities/demo_slot_entity.dart';
import '../controllers/child_demo_status_controller.dart';
import '../controllers/children_controller.dart';
import '../controllers/children_state.dart';
import '../controllers/demo_slots_controller.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../widgets/demo_booking_confirmation_popup.dart';
import '../widgets/animated_classroom_hero.dart';
import '../widgets/parent_hamburger_drawer.dart';
import 'parent_dashboard_screen.dart' show parentChildStatusProvider;

/// Screen recreating Demo Booking Dashboard (Node 72:477 in Figma).
/// Displays upcoming free demo slots and benefits with exact Figma styles.
class DemoBookingDashboardScreen extends ConsumerStatefulWidget {
  const DemoBookingDashboardScreen({super.key, this.courseId});

  final String? courseId;

  @override
  ConsumerState<DemoBookingDashboardScreen> createState() =>
      _DemoBookingDashboardScreenState();
}

class _DemoBookingDashboardScreenState
    extends ConsumerState<DemoBookingDashboardScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  bool _isNavigating = false;
  late DateTime _selectedDate;
  bool _showAllDaySlots = false;
  bool _hasPromptedLinkChild = false;

  DateTime _normalizeDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final today = _normalizeDate(
        ref.read(currentDeviceDateProvider).toLocal(),
      );
      if (_selectedDate.isBefore(today)) {
        setState(() {
          _selectedDate = today;
          _showAllDaySlots = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selectedDate = _normalizeDate(
      ref.read(currentDeviceDateProvider).toLocal(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final onboardingState = ref.read(onboardingControllerProvider);
      if (onboardingState.availableCourses.isEmpty) {
        ref.read(onboardingControllerProvider.notifier).loadCourses();
      }
      final childrenState = ref.read(childrenControllerProvider);
      if (childrenState is ChildrenInitial) {
        ref.read(childrenControllerProvider.notifier).loadChildren();
      }
      final activeCourse =
          onboardingState.selectedCourse ??
          (onboardingState.availableCourses.isNotEmpty
              ? onboardingState.availableCourses.first
              : null);
      final effectiveCourseId = widget.courseId ?? activeCourse?.id;
      final activeStudentId = childrenState is ChildrenLoaded
          ? childrenState.activeChildId
          : null;

      final slotsState = ref.read(demoSlotsControllerProvider);
      if (slotsState is DemoSlotsInitial || widget.courseId != null) {
        ref
            .read(demoSlotsControllerProvider.notifier)
            .loadSlots(courseId: effectiveCourseId, studentId: activeStudentId);
      }

      if (activeStudentId != null) {
        ref
            .read(childDemoStatusControllerProvider.notifier)
            .resolveStatusForChild(studentId: activeStudentId);
      } else if (childrenState is ChildrenLoaded &&
          childrenState.children.isEmpty) {
        _maybePromptLinkChild();
      }
    });
  }

  void _maybePromptLinkChild() {
    if (_hasPromptedLinkChild || !mounted) return;
    _hasPromptedLinkChild = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showLinkChildPromptDialog();
    });
  }

  Future<void> _showLinkChildPromptDialog({bool fromBookingTap = false}) async {
    if (!mounted) return;
    final shouldAdd = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF0037B1).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Color(0xFF0037B1),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  fromBookingTap
                      ? 'Link a Child to Book Demo'
                      : 'Link Your Child First',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Add your child\'s profile first to book a free demo class, view schedules, and unlock their learning dashboard.',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 14.5,
              height: 1.45,
              color: context.themed(
                const Color(0xFF434655),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Later'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Add Child'),
            ),
          ],
        );
      },
    );

    if (shouldAdd == true && mounted) {
      await context.push(AppRoutePaths.onboardingChild);
      if (mounted) {
        ref
            .read(childrenControllerProvider.notifier)
            .loadChildren(isRefresh: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingControllerProvider);
    final childrenState = ref.watch(childrenControllerProvider);
    final slotsState = ref.watch(demoSlotsControllerProvider);
    final childDemoStatus = ref.watch(childDemoStatusControllerProvider);

    ChildEntity? activeChild;
    if (childrenState is ChildrenLoaded && childrenState.activeChildId != null) {
      for (final c in childrenState.children) {
        if (c.studentId == childrenState.activeChildId) {
          activeChild = c;
          break;
        }
      }
    }
    final activeChildStatusAsync = activeChild != null
        ? ref.watch(parentChildStatusProvider(activeChild.studentId))
        : null;
    final activeChildStatusMap = activeChildStatusAsync?.value;
    final isActiveChildEnrolled =
        activeChild != null &&
        activeChildStatusMap != null &&
        (activeChildStatusMap['state']?.toString().toUpperCase() == 'STATE_5' ||
            activeChildStatusMap['action']?.toString().toLowerCase() ==
                'dashboard');

    // Listen for child switching to refresh demo status
    ref.listen<ChildrenState>(childrenControllerProvider, (prev, next) {
      if (next is ChildrenLoaded && next.children.isEmpty) {
        _maybePromptLinkChild();
      }
      if (next is ChildrenLoaded && next.activeChildId != null) {
        final prevId = prev is ChildrenLoaded ? prev.activeChildId : null;
        if (prevId != next.activeChildId) {
          if (mounted) {
            setState(() {
              _showAllDaySlots = false;
            });
          }
          ref.read(childDemoStatusControllerProvider.notifier).reset();
          ref
              .read(childDemoStatusControllerProvider.notifier)
              .resolveStatusForChild(
                studentId: next.activeChildId!,
                forceRefresh: true,
              );

          final onboardingState = ref.read(onboardingControllerProvider);
          final activeCourse =
              onboardingState.selectedCourse ??
              (onboardingState.availableCourses.isNotEmpty
                  ? onboardingState.availableCourses.first
                  : null);
          final effectiveCourseId = widget.courseId ?? activeCourse?.id;
          ref
              .read(demoSlotsControllerProvider.notifier)
              .loadSlots(courseId: effectiveCourseId, studentId: next.activeChildId);
        }
      }
    });

    // Listen for transient booking feedback
    ref.listen<DemoSlotsState>(demoSlotsControllerProvider, (prev, next) {
      if (next is DemoSlotsLoaded) {
        if (next.bookingSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.bookingSuccessMessage!),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
          ref.read(demoSlotsControllerProvider.notifier).clearMessages();
        } else if (next.bookingErrorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.bookingErrorMessage!),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
          ref.read(demoSlotsControllerProvider.notifier).clearMessages();
        }
      }
    });

    return Scaffold(
      key: _scaffoldKey,
      drawer: const ParentHamburgerDrawer(activeItem: ''),
      floatingActionButton: childDemoStatus.shouldShowApplyFab
          ? FloatingActionButton.extended(
              key: const Key('apply_for_demo_class_button'),
              onPressed: _handleApplyForDemoClass,
              backgroundColor: const Color(0xFF0037B1),
              foregroundColor: Colors.white,
              elevation: 4.0,
              icon: const Icon(Icons.add_task_rounded, size: 20.0),
              label: Text(
                'Apply for Demo Class',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.themedColors(
              const [
                Color(0xFFF0E6FF), // rgb(240, 230, 255)
                Color(0xFFE6F0FF), // rgb(230, 240, 255)
              ],
              AppDarkColors.softCanvasGradient,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header - TopAppBar (Node 72:501)
              _buildTopAppBar(context),

              // Main Scrollable Area (Node 72:511)
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 768.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Enrolled child banner (shown ONLY when active child is already enrolled)
                          if (isActiveChildEnrolled) ...[
                            _buildEnrolledStudentBanner(
                              context,
                              activeChild,
                              onboardingState,
                            ),
                            const SizedBox(height: 16.0),
                          ],

                          // Booked demo card (shown when child has a confirmed upcoming/live demo)
                          if (childDemoStatus is ChildDemoScheduledTooEarly ||
                              childDemoStatus is ChildDemoEligibleToJoin) ...[
                            _buildScheduledDemoBookedCard(
                              context,
                              childDemoStatus,
                            ),
                            const SizedBox(height: 16.0),
                          ],

                          // Green status banner - Demo Request Received (Node 72:512)
                          _buildDemoRequestReceivedBanner(
                            onboardingState,
                            childDemoStatus,
                          ),

                          const SizedBox(height: 16.0),

                          // Section - Hero Card (Node 72:512)
                          _buildHeroCard(onboardingState),

                          const SizedBox(height: 24.0),

                          // Slots Section (Node 72:522) with live slots & functional child dropdown
                          _buildSlotsSection(
                            context,
                            onboardingState,
                            childrenState,
                            slotsState,
                          ),

                          const SizedBox(height: 24.0),

                          // Benefits Section (Node 72:578)
                          _buildBenefitsSection(childDemoStatus),

                          const SizedBox(height: 16.0),

                          // Footer Note (Node 72:597)
                          _buildFooterNote(),

                          const SizedBox(height: 80.0),
                        ],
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

  Widget _buildScheduledDemoBookedCard(
    BuildContext context,
    ChildDemoStatusState status,
  ) {
    final booking = status.booking!;
    final canJoin = status is ChildDemoEligibleToJoin;
    final teacherName = (booking.teacherName ?? '').trim();

    return Container(
      key: const Key('demo_dashboard_booked_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: canJoin
              ? context.themed(
                  const Color(0xFF86EFAC),
                  AppDarkColors.success.withValues(alpha: 0.45),
                )
              : context.themed(
                  const Color(0xFFBFDBFE),
                  AppDarkColors.border,
                ),
          width: 1.4,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12.0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42.0,
                height: 42.0,
                decoration: BoxDecoration(
                  color: canJoin
                      ? context.themed(
                          const Color(0xFFDCFCE7),
                          AppDarkColors.successBg,
                        )
                      : context.themed(
                          const Color(0xFFFEF3C7),
                          AppDarkColors.infoBg,
                        ),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Icon(
                  canJoin
                      ? Icons.videocam_rounded
                      : Icons.access_time_rounded,
                  color: canJoin
                      ? context.themed(
                          const Color(0xFF059669),
                          AppDarkColors.success,
                        )
                      : const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Session Booked',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        color: context.themed(
                          const Color(0xFF0F172A),
                          AppDarkColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      canJoin
                          ? 'Your demo class is ready to join now.'
                          : 'Your demo class is confirmed and ready.',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 13.0,
                        color: context.themed(
                          const Color(0xFF475569),
                          AppDarkColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14.0),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFF8FAFC),
                AppDarkColors.surfaceSecondary,
              ),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.courseName.isNotEmpty
                      ? booking.courseName
                      : 'Demo Session',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: context.themed(
                      const Color(0xFF0F172A),
                      AppDarkColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  booking.formattedDateTime,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 13.5,
                    color: context.themed(
                      const Color(0xFF475569),
                      AppDarkColors.textSecondary,
                    ),
                  ),
                ),
                if (teacherName.isNotEmpty) ...[
                  const SizedBox(height: 6.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Assigned Teacher',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.0,
                          color: context.themed(
                            const Color(0xFF64748B),
                            AppDarkColors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        teacherName,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: context.themed(
                            const Color(0xFF0F172A),
                            AppDarkColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14.0),
          SizedBox(
            width: double.infinity,
            height: 44.0,
            child: canJoin
                ? FilledButton.icon(
                    key: const Key('demo_booked_join_now_button'),
                    onPressed: () {
                      context.push(
                        AppRoutePaths.demoClassPreJoin,
                        extra: booking,
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    icon: const Icon(Icons.videocam_rounded, size: 18.0),
                    label: Text(
                      'Join Demo Class',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    key: const Key('demo_booked_waiting_button'),
                    onPressed: () {
                      context.push(
                        AppRoutePaths.demoClassWaiting,
                        extra: booking,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.themed(
                        const Color(0xFF1E4ED8),
                        AppDarkColors.primaryForeground,
                      ),
                      side: BorderSide(
                        color: context.themed(
                          const Color(0xFFBFDBFE),
                          AppDarkColors.border,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    icon: const Icon(Icons.schedule_rounded, size: 18.0),
                    label: Text(
                      'Join link will appear shortly before class',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnrolledStudentBanner(
    BuildContext context,
    ChildEntity child,
    OnboardingState onboardingState,
  ) {
    final firstName = child.firstName.trim().isNotEmpty
        ? child.firstName.trim()
        : child.displayName;
    final canSwitchSubject = onboardingState.availableCourses.length > 1;
    final successColor = context.themed(
      const Color(0xFF059669),
      AppDarkColors.success,
    );
    final primaryColor = context.themed(
      const Color(0xFF0037B1),
      AppDarkColors.primaryForeground,
    );

    return Container(
      key: const Key('enrolled_child_demo_banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: context.themed(
            const Color(0xFFBBF7D0),
            AppDarkColors.success.withValues(alpha: 0.4),
          ),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8.0,
            runSpacing: 6.0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 4.0,
                ),
                decoration: BoxDecoration(
                  color: context.themed(
                    const Color(0xFFDCFCE7),
                    AppDarkColors.successBg,
                  ),
                  borderRadius: BorderRadius.circular(9999.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 14.0,
                      color: successColor,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      'Enrolled',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: successColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (canSwitchSubject)
                InkWell(
                  key: const Key('enrolled_child_other_subject_tag'),
                  onTap: () =>
                      _showCourseSelectorBottomSheet(context, onboardingState),
                  borderRadius: BorderRadius.circular(9999.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: context.themed(
                        const Color(0xFFEFF6FF),
                        AppDarkColors.infoBg,
                      ),
                      borderRadius: BorderRadius.circular(9999.0),
                      border: Border.all(
                        color: context.themed(
                          const Color(0xFFBFDBFE),
                          AppDarkColors.border,
                        ),
                      ),
                    ),
                    child: Text(
                      'Book for Another Subject',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            '$firstName is already enrolled',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17.0,
              fontWeight: FontWeight.w700,
              color: context.themed(
                const Color(0xFF0F172A),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            'Book a free demo for another subject below, or return to the Learning Hub.',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13.5,
              height: 1.4,
              color: context.themed(
                const Color(0xFF475569),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14.0),
          SizedBox(
            width: double.infinity,
            height: 44.0,
            child: FilledButton.icon(
              key: const Key('go_to_learning_hub_button'),
              onPressed: () => context.go(AppRoutePaths.parentDashboard),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              icon: const Icon(Icons.school_rounded, size: 18.0),
              label: Text(
                'Go to Learning Hub',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoRequestReceivedBanner(
    OnboardingState onboardingState,
    ChildDemoStatusState demoStatus,
  ) {
    if (demoStatus is! ChildDemoPendingConfirmation) {
      return const SizedBox.shrink();
    }
    final courseName = demoStatus.courseName ??
        onboardingState.effectiveCourseName ??
        (onboardingState.availableCourses.isNotEmpty
            ? onboardingState.availableCourses.first.courseName
            : 'Selected Course');
    final resolvedLead = demoStatus.leadId ?? onboardingState.submissionLeadId;
    final leadRefText =
        (resolvedLead != null && resolvedLead.isNotEmpty)
        ? ' (Lead Ref: #$resolvedLead)'
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: context.themed(
          const Color(0xFFECFDF5),
          AppDarkColors.successBg,
        ),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(
            const Color(0xFFA7F3D0),
            const Color(0x4D10B981),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: context.themed(
              const Color(0xFF059669),
              AppDarkColors.success,
            ),
            size: 22.0,
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demo Request Received',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w700,
                    color: context.themed(
                      const Color(0xFF065F46),
                      AppDarkColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'Your request for $courseName has been registered with TrueLern.$leadRefText An academic counselor will contact you to verify and confirm your scheduled batch.',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 13.0,
                    height: 1.4,
                    color: const Color(0xFF047857),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left button: Back arrow when pushed from Dashboard/Parent stack, else Drawer hamburger
          if (canPop)
            IconButton(
              key: const Key('demo_dashboard_back_button'),
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: context.themed(
                  const Color(0xFF191C1E),
                  AppDarkColors.textPrimary,
                ),
                size: 20.0,
              ),
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              tooltip: 'Back',
            )
          else
            InkWell(
              key: const Key('demo_dashboard_hamburger_button'),
              onTap: () {
                _scaffoldKey.currentState?.openDrawer();
              },
              borderRadius: BorderRadius.circular(9999.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: SvgPicture.asset(
                  'assets/icons/demo_menu.svg',
                  width: 18.0,
                  height: 12.0,
                  colorFilter: context.isDarkMode
                      ? const ColorFilter.mode(
                          AppDarkColors.textPrimary,
                          BlendMode.srcIn,
                        )
                      : null,
                ),
              ),
            ),

          // Heading 1 - "Dashboard" (Node 72:505)
          Text(
            'Dashboard',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 25.5,
              fontWeight: FontWeight.w700,
              color: context.themed(
                const Color(0xFF191C1E),
                AppDarkColors.textPrimary,
              ),
              height: 32 / 24,
            ),
          ),

          // Notification Bell (matched to Home Dashboard)
          IconButton(
            key: const Key('demo_dashboard_notifications_button'),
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

  Widget _buildHeroCard(OnboardingState state) {
    CourseEntity? activeCourse = state.selectedCourse;
    if (widget.courseId != null && state.availableCourses.isNotEmpty) {
      try {
        activeCourse = state.availableCourses.firstWhere(
          (c) => c.id == widget.courseId,
        );
      } catch (_) {}
    }
    if (activeCourse == null && state.availableCourses.isNotEmpty) {
      activeCourse = state.availableCourses.first;
    }

    final courseTitle =
        activeCourse?.courseName ??
        state.effectiveCourseName ??
        'TrueLern Programs';
    final courseLevel = activeCourse?.level != null
        ? '${activeCourse!.level[0].toUpperCase()}${activeCourse.level.substring(1)}'
        : 'Foundational';
    final durationText = activeCourse?.formattedDuration.isNotEmpty == true
        ? ' • ${activeCourse!.formattedDuration}'
        : '';
    final ageText = state.childAge != null
        ? 'Free Demo • Age ${state.childAge} Years$durationText'
        : 'Free Demo • $courseLevel$durationText';

    final canChangeCourse = state.availableCourses.length > 1;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 2.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('demo_dashboard_hero_card'),
          onTap: canChangeCourse
              ? () => _showCourseSelectorBottomSheet(context, state)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Animated 2D skeletal classroom hero with FREE DEMO badge
              SizedBox(
                height: 192.0,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const AnimatedClassroomHero(height: 192.0),
                    Positioned(
                      left: 16.0,
                      top: 16.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B),
                          borderRadius: BorderRadius.circular(9999.0),
                        ),
                        child: Text(
                          'FREE DEMO',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.55,
                            color: const Color(0xFF191C1E),
                            height: 16 / 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Title and subtitle container (Node 72:517)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            courseTitle,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 21.5,
                              fontWeight: FontWeight.w600,
                              color: context.themed(
                                const Color(0xFF1F2937),
                                AppDarkColors.textPrimary,
                              ),
                              height: 28 / 20,
                            ),
                          ),
                        ),
                        if (canChangeCourse) ...[
                          const SizedBox(width: 8.0),
                          InkWell(
                            key: const Key('demo_dashboard_change_course_button'),
                            onTap: () =>
                                _showCourseSelectorBottomSheet(context, state),
                            borderRadius: BorderRadius.circular(8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 5.0,
                              ),
                              decoration: BoxDecoration(
                                color: context.themed(
                                  const Color(0xFFEFF6FF),
                                  AppDarkColors.infoBg,
                                ),
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(
                                  color: context.themed(
                                    const Color(0xFFBFDBFE),
                                    AppDarkColors.border,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Change',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: context.themed(
                                        const Color(0xFF1D4ED8),
                                        AppDarkColors.primaryForeground,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4.0),
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 14.0,
                                    color: context.themed(
                                      const Color(0xFF1D4ED8),
                                      AppDarkColors.primaryForeground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      ageText,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w400,
                        color: context.themed(
                          const Color(0xFF475569),
                          AppDarkColors.textSecondary,
                        ),
                        height: 20 / 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCourseSelectorBottomSheet(
    BuildContext context,
    OnboardingState state,
  ) {
    final activeCourseId =
        state.selectedCourseId ??
        (state.availableCourses.isNotEmpty
            ? state.availableCourses.first.id
            : null);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetContext.themed(
                        const Color(0xFFCBD5E1),
                        AppDarkColors.borderMedium,
                      ),
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  'Select Demo Course',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w700,
                    color: sheetContext.themed(
                      const Color(0xFF1E293B),
                      AppDarkColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.availableCourses.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (ctx, index) {
                      final course = state.availableCourses[index];
                      final isSelected = course.id == activeCourseId;

                      return ListTile(
                        key: Key('course_option_${course.id}'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        title: Text(
                          course.courseName,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 15.0,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? ctx.appColors.brandForeground
                                : ctx.themed(
                                    const Color(0xFF1E293B),
                                    AppDarkColors.textPrimary,
                                  ),
                          ),
                        ),
                        subtitle: Text(
                          '${course.courseCode}${course.formattedDuration.isNotEmpty ? " • ${course.formattedDuration}" : ""}',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 12.0,
                            color: ctx.themed(
                              const Color(0xFF64748B),
                              AppDarkColors.textMuted,
                            ),
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: ctx.appColors.brandForeground,
                                size: 20.0,
                              )
                            : null,
                        onTap: () {
                          ref
                              .read(onboardingControllerProvider.notifier)
                              .selectCourse(course);
                          final childrenState = ref.read(
                            childrenControllerProvider,
                          );
                          final activeStudentId =
                              childrenState is ChildrenLoaded
                              ? childrenState.activeChildId
                              : null;
                          ref
                              .read(demoSlotsControllerProvider.notifier)
                              .loadSlots(
                                courseId: course.id,
                                studentId: activeStudentId,
                              );
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlotsSection(
    BuildContext context,
    OnboardingState onboardingState,
    ChildrenState childrenState,
    DemoSlotsState slotsState,
  ) {
    final activeCourse =
        onboardingState.selectedCourse ??
        (onboardingState.availableCourses.isNotEmpty
            ? onboardingState.availableCourses.first
            : null);
    final effectiveCourseId = widget.courseId ?? activeCourse?.id;

    final now = ref.watch(currentDeviceDateProvider).toLocal();
    final today = _normalizeDate(now);
    final effectiveSelectedDate = _selectedDate.isBefore(today)
        ? today
        : _selectedDate;

    final upcomingSlots = slotsState is DemoSlotsLoaded
        ? slotsState.slots
              .where((slot) => !slot.startDateTime.toLocal().isBefore(now))
              .toList()
        : const <DemoSlotEntity>[];
    final daySlots = upcomingSlots
        .where(
          (slot) =>
              _isSameDay(slot.startDateTime.toLocal(), effectiveSelectedDate),
        )
        .toList();

    const int maxInitialSlots = 3;
    final hasMoreSlots = daySlots.length > maxInitialSlots;
    final visibleSlots = (hasMoreSlots && !_showAllDaySlots)
        ? daySlots.take(maxInitialSlots).toList()
        : daySlots;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading & Child Selector Row (Node 72:523)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Next Available Slots',
              style: GoogleFonts.hankenGrotesk(
                fontSize: 21.5,
                fontWeight: FontWeight.w600,
                color: context.themed(
                  const Color(0xFF191C1E),
                  AppDarkColors.textPrimary,
                ),
                height: 28 / 20,
              ),
            ),
            _buildChildSelector(context, childrenState, onboardingState),
          ],
        ),

        const SizedBox(height: 12.0),

        // Date Selector matching My Classes strip (Today onwards only)
        ClassesDateNavigator(
          key: const Key('demo_slots_date_navigator'),
          selectedDate: effectiveSelectedDate,
          initialAnchorDate: today,
          pastDays: 0,
          futureDays: 90,
          onDateSelected: (date) {
            setState(() {
              _selectedDate = _normalizeDate(date);
              _showAllDaySlots = false;
            });
          },
        ),

        const SizedBox(height: 12.0),

        if (slotsState is DemoSlotsLoading)
          _buildSlotsLoadingCard()
        else if (slotsState is DemoSlotsError)
          _buildSlotsErrorCard(
            slotsState.message,
            effectiveCourseId,
            childrenState,
          )
        else if (slotsState is DemoSlotsLoaded)
          if (slotsState.slots.isEmpty || upcomingSlots.isEmpty)
            _buildSlotsEmptyCard(effectiveCourseId, childrenState)
          else if (daySlots.isEmpty)
            _buildSelectedDateEmptyCard(
              selectedDate: effectiveSelectedDate,
              today: today,
              nextAvailableSlot: upcomingSlots.first,
            )
          else ...[
            for (final slot in visibleSlots) ...[
              _buildRealSlotCard(
                context,
                slot,
                onboardingState,
                childrenState,
                slotsState,
              ),
              const SizedBox(height: 16.0),
            ],
            if (hasMoreSlots)
              _buildSlotsSeeMoreButton(
                remainingCount: daySlots.length - maxInitialSlots,
                isExpanded: _showAllDaySlots,
                onTap: () {
                  setState(() {
                    _showAllDaySlots = !_showAllDaySlots;
                  });
                },
              ),
          ]
        else
          _buildSlotsLoadingCard(),
      ],
    );
  }

  Widget _buildChildSelector(
    BuildContext context,
    ChildrenState childrenState,
    OnboardingState onboardingState,
  ) {
    String childName = 'Select Child';
    String childInitial = 'C';

    if (childrenState is ChildrenLoading) {
      childName = 'Loading...';
      childInitial = '..';
    } else if (childrenState is ChildrenLoaded) {
      final active = childrenState.activeChild;
      if (active != null) {
        childName = active.displayName;
        childInitial = childName.trim().isNotEmpty
            ? (childName.trim().length >= 2
                  ? childName.trim().substring(0, 2).toUpperCase()
                  : childName.trim().toUpperCase())
            : 'C';
      } else if (childrenState.children.isNotEmpty) {
        childName = childrenState.children.first.displayName;
        childInitial = childName.trim().isNotEmpty
            ? (childName.trim().length >= 2
                  ? childName.trim().substring(0, 2).toUpperCase()
                  : childName.trim().toUpperCase())
            : 'C';
      } else {
        childName = onboardingState.childName.isNotEmpty
            ? onboardingState.childName
            : 'No Child Linked';
        childInitial = childName.trim().isNotEmpty
            ? (childName.trim().length >= 2
                  ? childName.trim().substring(0, 2).toUpperCase()
                  : childName.trim().toUpperCase())
            : 'NC';
      }
    } else if (childrenState is ChildrenError) {
      childName = 'Select Child';
      childInitial = '!';
    }

    return Builder(
      builder: (pillContext) {
        return GlassChildSelectorPill(
          pillKey: const Key('demo_dashboard_child_selector'),
          label: childName,
          initialText: childInitial,
          maxLabelWidth: 120.0,
          onTap: () => _showChildSelectionSheet(pillContext),
        );
      },
    );
  }

  void _showChildSelectionSheet(BuildContext anchorContext) {
    showGlassChildPopoverMenu(
      anchorContext: anchorContext,
      title: 'Select Child',
      showCloseButton: true,
      preferredWidth: 344.0,
      contentBuilder: (sheetContext) {
        return Consumer(
          builder: (context, ref, child) {
            final childrenState = ref.watch(childrenControllerProvider);
            return _buildChildSheetBody(sheetContext, childrenState);
          },
        );
      },
      footerBuilder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            height: 44.0,
            child: OutlinedButton(
              key: const Key('demo_dashboard_add_child_button'),
              onPressed: () async {
                Navigator.of(sheetContext).pop();
                // Navigate to existing child onboarding flow honestly
                await context.push(AppRoutePaths.onboardingChild);
                // Refresh linked children after returning
                ref
                    .read(childrenControllerProvider.notifier)
                    .loadChildren(isRefresh: true);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1).withValues(alpha: 0.08),
                side: BorderSide(
                  color: const Color(0xFF0037B1).withValues(alpha: 0.45),
                  width: 1.3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_rounded,
                    size: 19.0,
                    color: Color(0xFF0037B1),
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    'Add Child',
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0037B1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChildSheetBody(BuildContext context, ChildrenState state) {
    if (state is ChildrenLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 36.0),
        child: Center(
          child: Column(
            children: [
              const CircularProgressIndicator(color: Color(0xFF0037B1)),
              const SizedBox(height: 12.0),
              Text(
                'Loading linked children...',
                style: GoogleFonts.hankenGrotesk(
                  color: const Color(0xFF64748B),
                  fontSize: 13.0,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ChildrenError) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFEF4444),
                size: 36.0,
              ),
              const SizedBox(height: 8.0),
              Text(
                'Unable to load children: ${state.message}',
                textAlign: TextAlign.center,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13.0,
                  color: const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 12.0),
              TextButton.icon(
                onPressed: () {
                  ref.read(childrenControllerProvider.notifier).loadChildren();
                },
                icon: const Icon(Icons.refresh_rounded, size: 16.0),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ChildrenLoaded) {
      if (state.children.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
          child: Center(
            child: Column(
              children: [
                const Icon(
                  Icons.people_outline_rounded,
                  size: 40.0,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(height: 8.0),
                Text(
                  'No Linked Children Found',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'No child profiles are currently linked to this parent account. Tap Add Child below to register.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 13.0,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        children: [
          for (final child in state.children)
            _buildChildTile(
              context,
              child,
              child.studentId == state.activeChildId,
            ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildChildTile(
    BuildContext context,
    ChildEntity child,
    bool isSelected,
  ) {
    final initials = child.displayName.trim().isNotEmpty
        ? (child.displayName.trim().length >= 2
              ? child.displayName.trim().substring(0, 2).toUpperCase()
              : child.displayName.trim().toUpperCase())
        : 'C';

    final List<String> details = [];
    if (child.grade != null && child.grade!.isNotEmpty) {
      details.add('Grade: ${child.grade}');
    }
    if (child.age != null) {
      details.add('Age: ${child.age}');
    }
    if (child.studentCode != null && child.studentCode!.isNotEmpty) {
      details.add('Code: ${child.studentCode}');
    }
    final subtitle = details.join(' • ');

    return GlassChildOptionTile(
      tileKey: Key('child_option_${child.studentId}'),
      title: child.displayName,
      subtitle: subtitle,
      initialText: initials,
      avatarUrl: child.avatar,
      isSelected: isSelected,
      onTap: () {
        final onboardingState = ref.read(onboardingControllerProvider);
        final activeCourse =
            onboardingState.selectedCourse ??
            (onboardingState.availableCourses.isNotEmpty
                ? onboardingState.availableCourses.first
                : null);
        final effectiveCourseId = widget.courseId ?? activeCourse?.id;

        ref
            .read(childrenControllerProvider.notifier)
            .setActiveChild(child.studentId);
        ref.read(childDemoStatusControllerProvider.notifier).reset();
        ref
            .read(demoSlotsControllerProvider.notifier)
            .loadSlots(courseId: effectiveCourseId, studentId: child.studentId);
        ref
            .read(childDemoStatusControllerProvider.notifier)
            .resolveStatusForChild(
              studentId: child.studentId,
              forceRefresh: true,
            );
        Navigator.of(context).pop();
      },
    );
  }

  Widget _buildSlotsLoadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(
            const Color.fromRGBO(196, 197, 215, 0.1),
            AppDarkColors.border,
          ),
        ),
      ),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(
              color: context.themed(
                const Color(0xFF0037B1),
                AppDarkColors.primaryForeground,
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              'Checking available demo slots...',
              style: GoogleFonts.hankenGrotesk(
                color: context.themed(
                  const Color(0xFF64748B),
                  AppDarkColors.textMuted,
                ),
                fontSize: 13.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotsErrorCard(
    String message,
    String? courseId,
    ChildrenState childrenState,
  ) {
    final activeChildId = childrenState is ChildrenLoaded
        ? childrenState.activeChildId
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(const Color(0xFFFCA5A5), AppDarkColors.error),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: context.themed(const Color(0xFFEF4444), AppDarkColors.error),
            size: 32.0,
          ),
          const SizedBox(height: 8.0),
          Text(
            'Unable to load demo slots',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: context.themed(
                const Color(0xFFB91C1C),
                AppDarkColors.error,
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13.0,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12.0),
          TextButton.icon(
            onPressed: () {
              ref
                  .read(demoSlotsControllerProvider.notifier)
                  .loadSlots(courseId: courseId, studentId: activeChildId);
            },
            icon: const Icon(Icons.refresh_rounded, size: 16.0),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsEmptyCard(String? courseId, ChildrenState childrenState) {
    final activeChildId = childrenState is ChildrenLoaded
        ? childrenState.activeChildId
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(
            const Color.fromRGBO(196, 197, 215, 0.2),
            AppDarkColors.border,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 2.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52.0,
            height: 52.0,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFF1F5F9),
                AppDarkColors.surfaceSecondary,
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.event_busy_rounded,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textMuted,
              ),
              size: 26.0,
            ),
          ),
          const SizedBox(height: 14.0),
          Text(
            'No Demo Slots Available',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17.0,
              fontWeight: FontWeight.w600,
              color: context.themed(
                const Color(0xFF1E293B),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            'There are currently no free demo slots scheduled for this course. Please refresh or contact academic support.',
            textAlign: TextAlign.center,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13.0,
              height: 1.4,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16.0),
          InkWell(
            key: const Key('refresh_demo_slots_button'),
            onTap: () {
              ref
                  .read(demoSlotsControllerProvider.notifier)
                  .loadSlots(courseId: courseId, studentId: activeChildId);
            },
            borderRadius: BorderRadius.circular(8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10.0,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0037B1),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.refresh_rounded,
                    size: 16.0,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    'Refresh Availability',
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatSelectedDateLabel(DateTime date, DateTime today) {
    final diff = _normalizeDate(date).difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }

  Widget _buildSelectedDateEmptyCard({
    required DateTime selectedDate,
    required DateTime today,
    required DemoSlotEntity nextAvailableSlot,
  }) {
    final selectedLabel = _formatSelectedDateLabel(selectedDate, today);
    final nextLocalDate = _normalizeDate(
      nextAvailableSlot.startDateTime.toLocal(),
    );
    final nextDateLabel = _formatSelectedDateLabel(nextLocalDate, today);

    return Container(
      key: const Key('demo_slots_selected_day_empty_card'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 22.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(
            const Color.fromRGBO(196, 197, 215, 0.2),
            AppDarkColors.border,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 2.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.0,
            height: 48.0,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFF1F5F9),
                AppDarkColors.surfaceSecondary,
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.event_available_rounded,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textMuted,
              ),
              size: 24.0,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'No slots available for $selectedLabel',
            textAlign: TextAlign.center,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: context.themed(
                const Color(0xFF1E293B),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            'Select another date above or view the next available demo slots.',
            textAlign: TextAlign.center,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13.0,
              height: 1.4,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14.0),
          InkWell(
            key: const Key('jump_next_available_demo_date_button'),
            onTap: () {
              setState(() {
                _selectedDate = nextLocalDate;
                _showAllDaySlots = false;
              });
            },
            borderRadius: BorderRadius.circular(8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10.0,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0037B1),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                'View $nextDateLabel Slots',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsSeeMoreButton({
    required int remainingCount,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const Key('demo_slots_see_more_button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.0),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 13.0,
            ),
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFEFF6FF),
                AppDarkColors.infoBg,
              ),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: context.themed(
                  const Color(0xFFBFDBFE),
                  AppDarkColors.border,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isExpanded ? 'Show Less' : 'See More ($remainingCount)',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: context.themed(
                      const Color(0xFF0037B1),
                      AppDarkColors.primaryForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 6.0),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: context.themed(
                    const Color(0xFF0037B1),
                    AppDarkColors.primaryForeground,
                  ),
                  size: 20.0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRealSlotCard(
    BuildContext context,
    DemoSlotEntity slot,
    OnboardingState onboardingState,
    ChildrenState childrenState,
    DemoSlotsLoaded slotsState,
  ) {
    final isThisBooking =
        slotsState.isBooking && slotsState.bookingSlotId == slot.id;
    final activeCourse =
        onboardingState.selectedCourse ??
        (onboardingState.availableCourses.isNotEmpty
            ? onboardingState.availableCourses.first
            : null);
    final courseName =
        activeCourse?.courseName ??
        onboardingState.effectiveCourseName ??
        'TrueLern Course';
    final courseId =
        activeCourse?.id ?? onboardingState.selectedCourseId ?? slot.courseId;
    final isToday = slot.displayDayLabel.toUpperCase() == 'TODAY';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17.0),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: context.themed(
            const Color.fromRGBO(196, 197, 215, 0.1),
            AppDarkColors.border,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 1.0,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day label (e.g. TODAY / TOMORROW / 24 OCT)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                slot.displayDayLabel,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.55,
                  color: context.themed(
                    const Color(0xFF0037B1),
                    AppDarkColors.primaryForeground,
                  ),
                  height: 16 / 11,
                ),
              ),
              if (slot.instructorName != null &&
                  slot.instructorName!.isNotEmpty)
                Text(
                  'Instructor: ${slot.instructorName}',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: context.themed(
                      const Color(0xFF64748B),
                      AppDarkColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8.0),

          // Time value + PM/AM
          SizedBox(
            height: 56.0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  slot.formattedTime,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 48.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.96,
                    color: context.themed(
                      const Color(0xFF191C1E),
                      AppDarkColors.textPrimary,
                    ),
                    height: 56 / 48,
                  ),
                ),
                const SizedBox(width: 4.0),
                Text(
                  slot.period,
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w700,
                    color: context.themed(
                      const Color(0xFF434655),
                      AppDarkColors.textSecondary,
                    ),
                    height: 24 / 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8.0),

          // CTA: Book this demo
          InkWell(
            key: isToday
                ? const Key('book_demo_button_today')
                : Key('book_demo_button_${slot.id}'),
            onTap: slotsState.isBooking
                ? null
                : () {
                    final studentId = childrenState is ChildrenLoaded
                        ? childrenState.activeChildId ?? ''
                        : '';
                    if (studentId.isEmpty) {
                      _showLinkChildPromptDialog(fromBookingTap: true);
                      return;
                    }
                    final studentName = childrenState is ChildrenLoaded
                        ? childrenState.activeChild?.displayName
                        : null;

                    showDemoBookingConfirmationPopup(
                      context,
                      selectedDemo: courseName,
                      dateTime:
                          '${slot.displayDayLabel} at ${slot.formattedTime} ${slot.period}',
                      teacher: slot.instructorName ?? 'Assigned Instructor',
                      onConfirm: () async {
                        return await ref
                            .read(demoSlotsControllerProvider.notifier)
                            .bookSlot(
                              slot: slot,
                              studentId: studentId,
                              courseId: courseId,
                              courseName: courseName,
                              studentName: studentName,
                            );
                      },
                      onConfirmBooking: () async {
                        final success = await ref
                            .read(demoSlotsControllerProvider.notifier)
                            .bookSlot(
                              slot: slot,
                              studentId: studentId,
                              courseId: courseId,
                              courseName: courseName,
                              studentName: studentName,
                            );
                        if (!success) return null;
                        if (studentId.isNotEmpty) {
                          ref
                              .read(childDemoStatusControllerProvider.notifier)
                              .resolveStatusForChild(
                                studentId: studentId,
                                forceRefresh: true,
                              );
                        }
                        final currentState = ref.read(
                          demoSlotsControllerProvider,
                        );
                        if (currentState is DemoSlotsLoaded &&
                            currentState.lastConfirmedBooking != null) {
                          return currentState.lastConfirmedBooking;
                        }
                        return DemoBookingEntity(
                          bookingId: slot.id,
                          courseName: courseName,
                          studentName: studentName,
                          startDateTime: slot.startDateTime,
                          endDateTime: slot.endDateTime,
                          teacherName: slot.instructorName,
                          teacherStatus: slot.instructorName != null
                              ? 'Assigned'
                              : 'Finalizing',
                          status: 'scheduled',
                        );
                      },
                    );
                  },
            borderRadius: BorderRadius.circular(8.0),
            child: Container(
              width: double.infinity,
              height: 44.0,
              decoration: BoxDecoration(
                color: isThisBooking
                    ? const Color(0xFF93C5FD)
                    : const Color(0xFF1E4ED8),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isThisBooking) ...[
                    const SizedBox(
                      width: 18.0,
                      height: 18.0,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Text(
                      'Booking...',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Book this demo',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                        color: const Color(0xFFCAD3FF),
                        height: 20 / 14,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    SvgPicture.asset(
                      'assets/icons/demo_arrow_right.svg',
                      width: 13.33,
                      height: 13.33,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsSection(ChildDemoStatusState childDemoStatus) {
    final bool showJoinCard = childDemoStatus is ChildDemoEligibleToJoin ||
        childDemoStatus is ChildDemoScheduledTooEarly;

    return Column(
      children: [
        if (showJoinCard)
          _buildJoinDemoClassCard(context, childDemoStatus)
        else
          // 1. Free live demo (Node 72:579)
          _buildBenefitCard(
            bgColor: context.themed(
              const Color(0x336CF8BB), // rgba(108, 248, 187, 0.2)
              const Color(0x2410B981),
            ),
            borderColor: context.themed(
              const Color(0x4D6CF8BB), // rgba(108, 248, 187, 0.3)
              const Color(0x4D10B981),
            ),
            circleBgColor: context.themed(
              const Color(0x666CF8BB), // rgba(108, 248, 187, 0.4)
              const Color(0x3310B981),
            ),
            iconAsset: 'assets/icons/demo_video.svg',
            iconWidth: 20.0,
            iconHeight: 16.0,
            title: 'Free live demo',
          ),

        const SizedBox(height: 8.0),

        // 2. Expert faculty (Node 72:585)
        _buildBenefitCard(
          bgColor: context.themed(
            const Color(0x1AF59E0B), // rgba(245, 158, 11, 0.1)
            const Color(0x24F59E0B),
          ),
          borderColor: const Color(0x33F59E0B), // rgba(245, 158, 11, 0.2)
          circleBgColor: const Color(0x33F59E0B), // rgba(245, 158, 11, 0.2)
          iconAsset: 'assets/icons/demo_graduation.svg',
          iconWidth: 22.0,
          iconHeight: 18.0,
          title: 'Expert faculty',
        ),

        const SizedBox(height: 8.0),

        // 3. 45-minute session (Node 72:591)
        _buildBenefitCard(
          bgColor: context.themed(
            const Color(0x0D0037B1), // rgba(0, 55, 177, 0.05)
            AppDarkColors.infoBg,
          ),
          borderColor: context.themed(
            const Color(0x1A0037B1), // rgba(0, 55, 177, 0.1)
            const Color(0x4D3B82F6),
          ),
          circleBgColor: context.themed(
            const Color(0x1A0037B1), // rgba(0, 55, 177, 0.1)
            const Color(0x333B82F6),
          ),
          iconAsset: 'assets/icons/demo_clock.svg',
          iconWidth: 20.0,
          iconHeight: 20.0,
          title: '45-minute session',
        ),
      ],
    );
  }

  Widget _buildJoinDemoClassCard(
    BuildContext context,
    ChildDemoStatusState status,
  ) {
    String subtitle;
    Widget? statusBadge;
    Color circleBg = const Color(0x666CF8BB);
    Color cardBg = const Color(0x336CF8BB);
    Color borderColor = const Color(0x4D6CF8BB);

    if (status is ChildDemoEligibleToJoin) {
      subtitle = 'Session is ready • Tap to enter classroom';
      circleBg = const Color(0xFF10B981);
      cardBg = const Color(0x1A10B981);
      borderColor = const Color(0xFF10B981);
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'LIVE NOW',
          style: GoogleFonts.hankenGrotesk(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      );
    } else if (status is ChildDemoScheduledTooEarly) {
      subtitle = 'Scheduled: ${status.booking.formattedDateTime}';
      circleBg = const Color(0x666CF8BB);
      cardBg = const Color(0x336CF8BB);
      borderColor = const Color(0x4D6CF8BB);
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF0037B1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'SCHEDULED',
          style: GoogleFonts.hankenGrotesk(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    } else if (status is ChildDemoPendingConfirmation) {
      subtitle = 'Application submitted • Awaiting counselor';
      circleBg = const Color(0x33F59E0B);
      cardBg = const Color(0x1AF59E0B);
      borderColor = const Color(0x33F59E0B);
      statusBadge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFD97706),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'PENDING',
          style: GoogleFonts.hankenGrotesk(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    } else if (status is ChildDemoTerminal) {
      subtitle = status.isCancelled ? 'Session cancelled' : 'Session completed';
      circleBg = const Color(0x1A64748B);
      cardBg = const Color(0x0D64748B);
      borderColor = const Color(0x1A64748B);
    } else if (status is ChildDemoError) {
      subtitle = 'Unable to check status • Tap to retry';
      circleBg = const Color(0x1AEF4444);
      cardBg = const Color(0x0DEF4444);
      borderColor = const Color(0x33EF4444);
    } else if (status is ChildDemoLoading) {
      subtitle = 'Checking session status...';
    } else {
      subtitle = 'Access your scheduled demo class';
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('dashboard_join_demo_class_card'),
        onTap: () => _handleJoinDemoClassTap(context, status),
        borderRadius: BorderRadius.circular(12.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17.0),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 40.0,
                height: 40.0,
                decoration: BoxDecoration(
                  color: circleBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/demo_video.svg',
                  width: 20.0,
                  height: 16.0,
                  colorFilter: status is ChildDemoEligibleToJoin
                      ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                      : null,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Join Demo Class',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 17.0,
                            fontWeight: FontWeight.w600,
                            color: context.themed(
                              const Color(0xFF191C1E),
                              AppDarkColors.textPrimary,
                            ),
                            height: 24 / 16,
                          ),
                        ),
                        if (statusBadge != null) ...[
                          const SizedBox(width: 8.0),
                          statusBadge,
                        ],
                      ],
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: context.themed(
                          const Color(0xFF475569),
                          AppDarkColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16.0,
                color: context.themed(
                  const Color(0xFF0037B1),
                  AppDarkColors.primaryForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleJoinDemoClassTap(
    BuildContext context,
    ChildDemoStatusState status,
  ) {
    if (_isNavigating) return;

    final childrenState = ref.read(childrenControllerProvider);

    if (status is ChildDemoEligibleToJoin) {
      _isNavigating = true;
      final contextualBooking = _buildContextualBooking(status.booking, childrenState);
      final bookingId = contextualBooking.effectiveClassId;
      context.push(
        '${AppRoutePaths.demoClassPreJoin}?bookingId=$bookingId',
        extra: contextualBooking,
      ).then((_) {
        _isNavigating = false;
        final activeId = childrenState is ChildrenLoaded ? childrenState.activeChildId : null;
        if (activeId != null) {
          ref
              .read(childDemoStatusControllerProvider.notifier)
              .resolveStatusForChild(studentId: activeId, forceRefresh: true);
        }
      });
    } else if (status is ChildDemoScheduledTooEarly) {
      _isNavigating = true;
      final contextualBooking = _buildContextualBooking(status.booking, childrenState);
      final bookingId = contextualBooking.effectiveClassId;
      context.push(
        '${AppRoutePaths.demoClassWaiting}?bookingId=$bookingId',
        extra: contextualBooking,
      ).then((_) {
        _isNavigating = false;
        final activeId = childrenState is ChildrenLoaded ? childrenState.activeChildId : null;
        if (activeId != null) {
          ref
              .read(childDemoStatusControllerProvider.notifier)
              .resolveStatusForChild(studentId: activeId, forceRefresh: true);
        }
      });
    } else if (status is ChildDemoPendingConfirmation) {
      _showPendingConfirmationDialog(context, status);
    } else if (status is ChildDemoTerminal) {
      _showTerminalSessionDialog(context, status);
    } else if (status is ChildDemoError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status check failed: ${status.message}'),
          backgroundColor: const Color(0xFFEF4444),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: () {
              ref
                  .read(childDemoStatusControllerProvider.notifier)
                  .resolveStatusForChild(studentId: status.studentId, forceRefresh: true);
            },
          ),
        ),
      );
    } else if (status is ChildDemoLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checking demo class status... Please wait.'),
          duration: Duration(seconds: 1),
        ),
      );
    } else if (status is ChildDemoNone) {
      _showNoDemoDialog(context);
    }
  }

  void _handleApplyForDemoClass() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        350.0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Select an available slot below to apply for your free demo class.'),
        backgroundColor: Color(0xFF0037B1),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  DemoBookingEntity _buildContextualBooking(
    DemoBookingEntity booking,
    ChildrenState childrenState,
  ) {
    final linkedChildren = childrenState is ChildrenLoaded
        ? childrenState.children
        : <ChildEntity>[];
    final authoritativeChild = resolveAuthoritativeStudent(
      booking: booking,
      linkedChildren: linkedChildren,
    );

    final resolvedStudentName = authoritativeChild?.displayName ??
        booking.studentName;
    final resolvedStudentId =
        authoritativeChild?.studentId ?? booking.studentId;
    final resolvedStudentCode =
        authoritativeChild?.studentCode ?? booking.studentCode;

    return DemoBookingEntity(
      bookingId: booking.bookingId,
      liveClassId: booking.liveClassId,
      demoCode: booking.demoCode,
      courseName: booking.courseName,
      studentName: resolvedStudentName,
      studentId: resolvedStudentId,
      studentCode: resolvedStudentCode,
      startDateTime: booking.startDateTime,
      endDateTime: booking.endDateTime,
      teacherName: booking.teacherName,
      teacherStatus: booking.teacherStatus,
      status: booking.status,
      meetingUrl: booking.meetingUrl,
      joinEligible: booking.joinEligible,
      duration: booking.duration,
    );
  }

  void _showPendingConfirmationDialog(
    BuildContext context,
    ChildDemoPendingConfirmation status,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.hourglass_top_rounded, color: Color(0xFF059669), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Application Submitted',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your demo class request for ${status.courseName ?? "your selected course"} has been submitted and is currently awaiting academic counselor scheduling and confirmation.',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  height: 1.4,
                  color: const Color(0xFF334155),
                ),
              ),
              if (status.leadId != null && status.leadId!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Reference ID: #${status.leadId}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Our counselors will contact you to confirm batch timings and teacher assignment before the session.',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(
                'Understood',
                style: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTerminalSessionDialog(
    BuildContext context,
    ChildDemoTerminal status,
  ) {
    final isCancelled = status.isCancelled;
    final isCompleted = status.booking.status.trim().toLowerCase() == 'completed';
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isCancelled
                ? 'Demo Class Cancelled'
                : (isCompleted ? 'Demo Class Concluded' : 'Demo Class Missed'),
            style: GoogleFonts.hankenGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isCancelled
                ? 'This demo session was cancelled. You can select another available slot below to apply for a new demo class.'
                : (isCompleted
                      ? 'This demo class has ended. Thank you for attending! If you would like to book another demo, please select a new slot below.'
                      : 'The scheduled demo time has passed without attendance. Please select a new available slot below to book another demo.'),
            style: GoogleFonts.hankenGrotesk(
              fontSize: 14,
              height: 1.4,
              color: const Color(0xFF334155),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                _handleApplyForDemoClass();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1),
                foregroundColor: Colors.white,
              ),
              child: const Text('Book New Demo'),
            ),
          ],
        );
      },
    );
  }

  void _showNoDemoDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'No Demo Scheduled',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'No demo class has been scheduled for this child yet. Tap "Apply for Demo Class" to book a free live demo session.',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 14,
              height: 1.4,
              color: const Color(0xFF334155),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                _handleApplyForDemoClass();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0037B1),
                foregroundColor: Colors.white,
              ),
              child: const Text('Apply for Demo Class'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBenefitCard({
    required Color bgColor,
    required Color borderColor,
    required Color circleBgColor,
    required String iconAsset,
    required double iconWidth,
    required double iconHeight,
    required String title,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: circleBgColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              iconAsset,
              width: iconWidth,
              height: iconHeight,
            ),
          ),
          const SizedBox(width: 16.0),
          Text(
            title,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17.0,
              fontWeight: FontWeight.w600,
              color: context.themed(
                const Color(0xFF191C1E),
                AppDarkColors.textPrimary,
              ),
              height: 24 / 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterNote() {
    return Center(
      child: Text(
        'FREE DEMO • 45 MINS • EXPERT INSTRUCTOR\n• NO COMMITMENT',
        textAlign: TextAlign.center,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.1,
          color: context.themed(
            const Color(0xFF475569),
            AppDarkColors.textMuted,
          ),
          height: 22 / 11,
        ),
      ),
    );
  }
}
