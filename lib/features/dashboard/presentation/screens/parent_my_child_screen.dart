import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/child_entity.dart';
import '../controllers/children_controller.dart';
import '../controllers/children_state.dart';
import '../widgets/add_child_bottom_sheet.dart';

/// Parent My Child Screen â€” Integrated with real Authoritative Children APIs.
///
/// Figma Source of Truth: `Parent(full app)_TreLern`, Frame: `My children` (Node 76:962).
/// Features:
/// - Fetches real children list from GET /api/parent/children via [childrenControllerProvider].
/// - Renders every child returned by the backend (never hardcoded, never limited to 2).
/// - Enriches each child card with verified metrics from GET /api/parent/children/{id}/dashboard.
/// - Selecting "VIEW CHILD" sets active child context and navigates to Dashboard.
/// - "ADD CHILD" card opens a modal to submit POST /api/parent/children to live backend.
/// - Preserves exact Figma typography, colors, layout, and dashed add card design.
class ParentMyChildScreen extends ConsumerStatefulWidget {
  const ParentMyChildScreen({super.key});

  @override
  ConsumerState<ParentMyChildScreen> createState() =>
      _ParentMyChildScreenState();
}

class _ParentMyChildScreenState extends ConsumerState<ParentMyChildScreen> {
  static const _imgTrueLernLogo = 'assets/images/truelern_logo.png';
  static const _svgAddChild = 'assets/icons/ic_add_child.svg';
  static const _svgGroupProfile = 'assets/icons/ic_group_profile.svg';

  @override
  void initState() {
    super.initState();
    // Always force a fresh fetch every time this screen opens.
    // The ChildrenInitial guard was causing stale/cached data (e.g. only 2
    // children) to persist when the provider was already ChildrenLoaded from
    // a prior navigation. Using isRefresh: true keeps the existing list
    // visible during the reload instead of blanking the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(childrenControllerProvider.notifier)
          .loadChildren(isRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final childrenState = ref.watch(childrenControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutePaths.parentProfile);
        }
      },
      child: Scaffold(
        key: const Key('parent_my_child_screen'),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: context.themedColors(
                const [
                  Color(0xFFF3E8FF), // rgb(243, 232, 255)
                  Color(0xFFE0F2FE), // rgb(224, 242, 254)
                  Color(0xFFFFFFFF), // rgb(255, 255, 255)
                ],
                AppDarkColors.canvasGradient,
              ),
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header - TopAppBar (Node 76:1046)
                _buildTopAppBar(context),

                // Scrollable content (Node 76:963)
                Expanded(
                  child: RefreshIndicator(
                    color: context.themed(
                      const Color(0xFF0037B1),
                      AppDarkColors.primaryForeground,
                    ),
                    onRefresh: () => ref
                        .read(childrenControllerProvider.notifier)
                        .loadChildren(isRefresh: true),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 24),

                          // Title & Subtitle Container (Node 76:964)
                          Text(
                            'My Child',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              height: 36 / 28,
                              color: context.themed(
                                const Color(0xFF1A1B23),
                                AppDarkColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Select a profile to view their learning journey.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 17,
                              fontWeight: FontWeight.w400,
                              height: 24 / 16,
                              color: context.themed(
                                const Color(0xFF434655),
                                AppDarkColors.textSecondary,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // State-driven Children List
                          _buildChildrenSection(context, childrenState),

                          const SizedBox(height: 24),

                          // Button - Add Child Card (Node 76:1040)
                          _buildAddChildCard(context),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// TopAppBar matching transparent Home Screen AppBar geometry
  Widget _buildTopAppBar(BuildContext context) {
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left back button (Node 101:50)
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              borderRadius: BorderRadius.circular(9999),
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutePaths.parentProfile);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: context.themed(
                    const Color(0xFF191C1E),
                    AppDarkColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),

          // Center logo (Node 76:1807)
          Image.asset(
            _imgTrueLernLogo,
            width: 120,
            height: 41,
            fit: BoxFit.contain,
            color: context.isDarkMode ? AppDarkColors.textPrimary : null,
            errorBuilder: (context, error, stackTrace) => Text(
              'TrueLern',
              style: GoogleFonts.hankenGrotesk(
                fontSize: 23.5,
                fontWeight: FontWeight.w700,
                color: context.themed(
                  const Color(0xFF0037B1),
                  AppDarkColors.primaryForeground,
                ),
              ),
            ),
          ),

          // Right trailing icon (Node 76:1049)
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(9999),
              onTap: () {
                _openAddChildModal(context);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                child: SvgPicture.asset(
                  _svgGroupProfile,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    context.themed(
                      const Color(0xFF0037B1),
                      AppDarkColors.primaryForeground,
                    ),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the stateful list of child cards
  Widget _buildChildrenSection(BuildContext context, ChildrenState state) {
    if (state is ChildrenLoading || state is ChildrenInitial) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                context.themed(
                  const Color(0xFF0037B1),
                  AppDarkColors.primaryForeground,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading linked children...',
              style: GoogleFonts.hankenGrotesk(
                color: context.themed(
                  const Color(0xFF434655),
                  AppDarkColors.textSecondary,
                ),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (state is ChildrenError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.themed(
            const Color(0xFFFFF1F2),
            AppDarkColors.errorBg,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.themed(
              const Color(0xFFFECDD3),
              AppDarkColors.error.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: context.themed(
                const Color(0xFFE11D48),
                AppDarkColors.error,
              ),
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              'Failed to load children',
              style: GoogleFonts.hankenGrotesk(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.themed(
                  const Color(0xFF9F1239),
                  AppDarkColors.error,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: GoogleFonts.hankenGrotesk(
                fontSize: 13,
                color: context.themed(
                  const Color(0xFF4C0519),
                  AppDarkColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(childrenControllerProvider.notifier).loadChildren(),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.themed(
                  const Color(0xFF0037B1),
                  AppDarkColors.primary,
                ),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (state is ChildrenLoaded) {
      final children = state.children;
      if (children.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: context.themed(Colors.white, AppDarkColors.surface),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.themed(
                const Color(0xFFE2E8F0),
                AppDarkColors.border,
              ),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.themed(
                    const Color(0xFFEFF6FF),
                    AppDarkColors.infoBg,
                  ),
                ),
                child: Icon(
                  Icons.family_restroom_rounded,
                  size: 32,
                  color: context.themed(
                    const Color(0xFF0037B1),
                    AppDarkColors.primaryForeground,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No Children Linked Yet',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.themed(
                    const Color(0xFF1E293B),
                    AppDarkColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your child to start tracking their classes, attendance, and learning progress.',
                textAlign: TextAlign.center,
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  color: context.themed(
                    const Color(0xFF64748B),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Render all authoritative children returned by the backend
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            _ChildCardItem(
              key: Key('my_child_card_${children[i].studentId}'),
              child: children[i],
              index: i,
              isActive: children[i].studentId == state.activeChildId,
              onSelect: () {
                ref
                    .read(childrenControllerProvider.notifier)
                    .setActiveChild(children[i].studentId);
                context.go(AppRoutePaths.parentDashboard);
              },
            ),
            if (i < children.length - 1) const SizedBox(height: 24),
          ],
        ],
      );
    }

    return const SizedBox.shrink();
  }

  /// Button - Add Child Card matching Figma Node 76:1040
  Widget _buildAddChildCard(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(
        color: context.themed(
          const Color(0xFFC4C5D7),
          AppDarkColors.borderMedium,
        ),
        strokeWidth: 2,
        radius: 16,
        dashWidth: 6,
        dashSpace: 4,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openAddChildModal(context),
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: context.themed(
                Colors.white.withValues(alpha: 0.5),
                AppDarkColors.surface.withValues(alpha: 0.65),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Circle with + icon (Node 76:1041)
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.themed(
                        const Color(0xFFE8E7F3),
                        AppDarkColors.surfaceSecondary,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        _svgAddChild,
                        width: 19,
                        height: 19,
                        colorFilter: ColorFilter.mode(
                          context.themed(
                            const Color(0xFF434655),
                            AppDarkColors.textSecondary,
                          ),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ADD CHILD',
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      height: 24 / 16,
                      color: context.themed(
                        const Color(0xFF434655),
                        AppDarkColors.textSecondary,
                      ),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the shared Add Child bottom modal sheet
  void _openAddChildModal(BuildContext context) {
    showAddChildModal(context);
  }
}

/// Child Card widget with live backend metrics integration
class _ChildCardItem extends ConsumerWidget {
  const _ChildCardItem({
    super.key,
    required this.child,
    required this.index,
    required this.isActive,
    required this.onSelect,
  });

  final ChildEntity child;
  final int index;
  final bool isActive;
  final VoidCallback onSelect;

  static const _imgAvatarMia = 'assets/images/avatar_mia.png';
  static const _imgAvatarAlex = 'assets/images/avatar_alex.png';
  static const _svgSpeaking = 'assets/icons/ic_speaking.svg';
  static const _svgThinking = 'assets/icons/ic_thinking.svg';
  static const _svgArrowRight = 'assets/icons/ic_arrow_right.svg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rotating accent color palette matching Figma aesthetics
    final palettes = [
      (
        accentColor: const Color(0xFF22D3EE), // Cyan (Mia)
        skillPillBgColor: const Color(0x1A22D3EE),
        defaultAvatar: _imgAvatarMia,
        skillIcon: _svgSpeaking,
      ),
      (
        accentColor: const Color(0xFFA855F7), // Purple (Alex)
        skillPillBgColor: const Color(0x1AA855F7),
        defaultAvatar: _imgAvatarAlex,
        skillIcon: _svgThinking,
      ),
      (
        accentColor: const Color(0xFF3B82F6), // Blue
        skillPillBgColor: const Color(0x1A3B82F6),
        defaultAvatar: _imgAvatarAlex,
        skillIcon: _svgSpeaking,
      ),
      (
        accentColor: const Color(0xFF10B981), // Emerald
        skillPillBgColor: const Color(0x1A10B981),
        defaultAvatar: _imgAvatarMia,
        skillIcon: _svgThinking,
      ),
      (
        accentColor: const Color(0xFFF59E0B), // Amber
        skillPillBgColor: const Color(0x1AF59E0B),
        defaultAvatar: _imgAvatarAlex,
        skillIcon: _svgSpeaking,
      ),
    ];

    final theme = palettes[index % palettes.length];

    // Read real child dashboard metrics if available from GET /parent/children/{id}/dashboard
    final dashboardAsync = ref.watch(
      childDashboardMetricsProvider(child.studentId),
    );

    String skill = child.grade ?? 'General Curriculum';
    String attendanceText = '--';
    double attendanceValue = 0.0;
    String progressText = '--';
    double progressValue = 0.0;

    dashboardAsync.whenData((dashboard) {
      if (dashboard.enrolledBatches.isNotEmpty) {
        skill =
            dashboard.enrolledBatches.first.courseName ??
            dashboard.enrolledBatches.first.batchName;
      } else if (dashboard.activeTopic != null &&
          dashboard.activeTopic!.isNotEmpty) {
        skill = dashboard.activeTopic!;
      }

      if (dashboard.attendanceRate != null) {
        final rate = dashboard.attendanceRate!;
        attendanceText = '${rate.toInt()}%';
        attendanceValue = (rate / 100.0).clamp(0.0, 1.0);
      }

      final academicProg =
          dashboard.overallProgress ??
          (dashboard.enrolledBatches.isNotEmpty
              ? dashboard.enrolledBatches.first.progressPercentage
              : null);
      if (academicProg != null) {
        progressText = '${academicProg.toInt()}%';
        progressValue = (academicProg / 100.0).clamp(0.0, 1.0);
      }
    });

    // Determine age or identifier badge
    final tagText = child.age != null
        ? 'Age ${child.age}'
        : (child.grade != null && child.grade!.isNotEmpty
              ? child.grade!
              : (child.studentCode != null && child.studentCode!.isNotEmpty
                    ? child.studentCode!
                    : (child.status != null
                          ? child.status!.toUpperCase()
                          : 'Student')));

    // Select avatar based on gender/asset
    final avatarAsset = (child.gender?.toLowerCase() == 'female')
        ? _imgAvatarMia
        : ((child.gender?.toLowerCase() == 'male')
              ? _imgAvatarAlex
              : theme.defaultAvatar);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: theme.accentColor, width: 4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.only(left: 24, right: 20, top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Avatar + Name/Age + Skill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.themed(
                    const Color(0xFFF3F2FE),
                    AppDarkColors.surfaceSecondary,
                  ),
                  border: Border.all(
                    color: isActive
                        ? context.themed(
                            const Color(0xFF0037B1),
                            AppDarkColors.primaryForeground,
                          )
                        : context.themed(Colors.white, AppDarkColors.surface),
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: ClipOval(
                  child:
                      (child.avatar != null && child.avatar!.startsWith('http'))
                      ? Image.network(
                          child.avatar!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                                avatarAsset,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                        )
                      : Image.asset(
                          avatarAsset,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.person_rounded,
                            size: 36,
                            color: theme.accentColor,
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 16),

              // Name, Tag, Skill Overlay
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Tag Row
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            child.displayName.isNotEmpty
                                ? child.displayName
                                : 'Student',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 21.5,
                              fontWeight: FontWeight.w600,
                              height: 28 / 20,
                              color: context.themed(
                                const Color(0xFF1A1B23),
                                AppDarkColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.themed(
                              const Color(0xFFEDEDF9),
                              AppDarkColors.surfaceSecondary,
                            ),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            tagText,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 16 / 12,
                              color: context.themed(
                                const Color(0xFF434655),
                                AppDarkColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.themed(
                                const Color(0xFFDCFCE7),
                                AppDarkColors.successBg,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'ACTIVE',
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: context.themed(
                                  const Color(0xFF15803D),
                                  AppDarkColors.success,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Skill Overlay Pill (Node 76:979 / 76:1014)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.skillPillBgColor,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            theme.skillIcon,
                            width: 14,
                            height: 14,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              skill,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 16 / 12,
                                color: context.themed(
                                  const Color(0xFF1A1B23),
                                  AppDarkColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Child Metadata Chips (Real API fields)
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (child.studentCode != null && child.studentCode!.isNotEmpty)
                _InfoBadge(
                  icon: Icons.badge_outlined,
                  text: child.studentCode!,
                  textColor: context.themed(
                    const Color(0xFF475569),
                    AppDarkColors.textSecondary,
                  ),
                  bgColor: context.themed(
                    const Color(0xFFF1F5F9),
                    AppDarkColors.surfaceSecondary,
                  ),
                ),
              if (child.relationshipType != null &&
                  child.relationshipType!.isNotEmpty)
                _InfoBadge(
                  icon: Icons.people_outline_rounded,
                  text: child.relationshipType!.toUpperCase(),
                  textColor: context.themed(
                    const Color(0xFF4338CA),
                    AppDarkColors.primaryForeground,
                  ),
                  bgColor: context.themed(
                    const Color(0xFFEEF2FF),
                    AppDarkColors.primaryTonal,
                  ),
                ),
              if (child.isCustodial == true)
                _InfoBadge(
                  icon: Icons.shield_outlined,
                  text: 'Custodial',
                  textColor: context.themed(
                    const Color(0xFF0369A1),
                    const Color(0xFF38BDF8),
                  ),
                  bgColor: context.themed(
                    const Color(0xFFE0F2FE),
                    AppDarkColors.infoBg,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 18),

          // Two Bento Metric Boxes (Node 76:984 / 76:1019)
          Row(
            children: [
              // Box 1: Overall Progress (Node 76:985 / 76:1020)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFFAF8FF),
                      AppDarkColors.surfaceSecondary,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overall Progress',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 16 / 12,
                          color: context.themed(
                            const Color(0xFF434655),
                            AppDarkColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progressText,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 21.5,
                          fontWeight: FontWeight.w600,
                          height: 28 / 20,
                          color: context.themed(
                            const Color(0xFF0037B1),
                            AppDarkColors.primaryForeground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9999),
                        child: LinearProgressIndicator(
                          value: progressValue,
                          minHeight: 6,
                          backgroundColor: context.themed(
                            const Color(0xFFF1F5F9),
                            AppDarkColors.border,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Box 2: Attendance (Node 76:993 / 76:1028)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFFAF8FF),
                      AppDarkColors.surfaceSecondary,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attendance',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 16 / 12,
                          color: context.themed(
                            const Color(0xFF434655),
                            AppDarkColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        attendanceText,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 21.5,
                          fontWeight: FontWeight.w600,
                          height: 28 / 20,
                          color: context.themed(
                            const Color(0xFF1A1B23),
                            AppDarkColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9999),
                        child: LinearProgressIndicator(
                          value: attendanceValue,
                          minHeight: 6,
                          backgroundColor: context.themed(
                            const Color(0xFFF1F5F9),
                            AppDarkColors.border,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            context.themed(
                              const Color(0xFF0037B1),
                              AppDarkColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Action Buttons: VIEW CHILD & UNLINK CHILD
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    key: Key('view_child_button_${child.studentId}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.themed(
                        const Color(0xFF1E4ED8),
                        AppDarkColors.primary,
                      ),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: onSelect,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'VIEW CHILD',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SvgPicture.asset(
                          _svgArrowRight,
                          width: 12,
                          height: 12,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    key: Key('unlink_child_button_${child.studentId}'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: context.themed(
                          const Color(0xFFFECDD3),
                          AppDarkColors.error.withValues(alpha: 0.4),
                        ),
                      ),
                      backgroundColor: context.themed(
                        const Color(0xFFFFF1F2),
                        AppDarkColors.errorBg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _confirmUnlinkChild(context, ref, child),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.link_off_rounded,
                          size: 16,
                          color: context.themed(
                            const Color(0xFFE11D48),
                            AppDarkColors.error,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'UNLINK',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: context.themed(
                              const Color(0xFFE11D48),
                              AppDarkColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmUnlinkChild(
    BuildContext context,
    WidgetRef ref,
    ChildEntity child,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        bool isUnlinking = false;
        String? unlinkError;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: context.themed(
                Colors.white,
                AppDarkColors.surface,
              ),
              elevation: 4,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Section: Icon & Title
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: context.themed(
                                const Color(0xFFFFF1F2),
                                AppDarkColors.errorBg,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.link_off_rounded,
                              color: context.themed(
                                const Color(0xFFE11D48),
                                AppDarkColors.error,
                              ),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Unlink Child',
                              style: GoogleFonts.hankenGrotesk(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: context.themed(
                                  const Color(0xFF0F172A),
                                  AppDarkColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Confirmation Text
                      Text(
                        'Are you sure you want to unlink ${child.displayName} from your parent account?',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: context.themed(
                            const Color(0xFF1E293B),
                            AppDarkColors.textPrimary,
                          ),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This will remove access to their classes, assignments, and progress.',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: context.themed(
                            const Color(0xFF64748B),
                            AppDarkColors.textSecondary,
                          ),
                          height: 1.4,
                        ),
                      ),
                      if (unlinkError != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.themed(
                              const Color(0xFFFFF1F2),
                              AppDarkColors.errorBg,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: context.themed(
                                const Color(0xFFFECDD3),
                                AppDarkColors.error.withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                          child: Text(
                            unlinkError!,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 12,
                              color: context.themed(
                                const Color(0xFFE11D48),
                                AppDarkColors.error,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Button Section: [ Cancel ]   [ Unlink ]
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: OutlinedButton(
                                onPressed: isUnlinking
                                    ? null
                                    : () => Navigator.of(dialogCtx).pop(),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: context.themed(
                                    Colors.white,
                                    AppDarkColors.surfaceSecondary,
                                  ),
                                  foregroundColor: context.themed(
                                    const Color(0xFF334155),
                                    AppDarkColors.textPrimary,
                                  ),
                                  side: BorderSide(
                                    color: context.themed(
                                      const Color(0xFFE2E8F0),
                                      AppDarkColors.border,
                                    ),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.hankenGrotesk(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: context.themed(
                                      const Color(0xFF334155),
                                      AppDarkColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                key: Key(
                                  'confirm_unlink_button_${child.studentId}',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE11D48),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: isUnlinking
                                    ? null
                                    : () async {
                                        setDialogState(() {
                                          isUnlinking = true;
                                          unlinkError = null;
                                        });
                                        try {
                                          await ref
                                              .read(addChildRepositoryProvider)
                                              .unlinkChild(
                                                childStudentId: child.studentId,
                                              );
                                          await ref
                                              .read(
                                                childrenControllerProvider
                                                    .notifier,
                                              )
                                              .loadChildren(isRefresh: true);
                                          if (dialogCtx.mounted) {
                                            Navigator.of(dialogCtx).pop();
                                          }
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${child.displayName} has been unlinked.',
                                                ),
                                                backgroundColor: const Color(
                                                  0xFF10B981,
                                                ),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          setDialogState(() {
                                            isUnlinking = false;
                                            unlinkError = e
                                                .toString()
                                                .replaceFirst(
                                                  RegExp(r'^Exception:\s*'),
                                                  '',
                                                );
                                          });
                                        }
                                      },
                                child: isUnlinking
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Unlink',
                                        style: GoogleFonts.hankenGrotesk(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Small info badge chip for metadata
class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.text,
    required this.textColor,
    required this.bgColor,
  });

  final IconData icon;
  final String text;
  final Color textColor;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter to render exact dashed border around rounded rectangle
class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashWidth;
  final double dashSpace;

  _DashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashWidth,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final dashedPath = Path();

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final length = (distance + dashWidth < metric.length)
            ? dashWidth
            : metric.length - distance;
        dashedPath.addPath(
          metric.extractPath(distance, distance + length),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}
