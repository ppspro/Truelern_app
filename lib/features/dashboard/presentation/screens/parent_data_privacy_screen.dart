import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../certificates/presentation/screens/certificate_pdf_viewer_screen.dart';
import '../../data/services/parent_data_export_service.dart';
import '../widgets/security_privacy_sub_app_bar.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/children_controller.dart';
import '../controllers/children_state.dart';

/// Screen 5 — Data & Privacy.
///
/// Sections:
/// 1. Download Your Data card (with "Request Data Download" action)
/// 2. Delete Account card (destructive styling & strict confirmation dialog)
/// 3. "What data is included?" informational breakdown
class ParentDataPrivacyScreen extends ConsumerStatefulWidget {
  const ParentDataPrivacyScreen({super.key});

  @override
  ConsumerState<ParentDataPrivacyScreen> createState() =>
      _ParentDataPrivacyScreenState();
}

class _ParentDataPrivacyScreenState
    extends ConsumerState<ParentDataPrivacyScreen> {
  static const _exportService = ParentDataExportService();
  bool _isDownloading = false;
  ParentDataExportFormat? _activeFormat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('parent_data_privacy_screen'),
      backgroundColor: context.themed(
        const Color(0xFFFAF8FF),
        AppDarkColors.background,
      ),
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
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SecurityPrivacySubAppBar(title: 'Data & Privacy'),
              Expanded(
                child: AppRefreshIndicator(
                  onRefresh: () async {
                    await Future.delayed(const Duration(milliseconds: 300));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You can download your data or delete your account at any time.',
                              style: AppTypography.bodyMedium.copyWith(
                                color: context.themed(
                                  const Color(0xFF64748B),
                                  AppDarkColors.textSecondary,
                                ),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Section 1: Download Your Data Card
                            _buildDownloadCard(context),
                            const SizedBox(height: 20),

                            // Section 2: Delete Account Card (Destructive)
                            _buildDeleteAccountCard(context),
                            const SizedBox(height: 24),

                            // Section 3: What data is included?
                            _buildWhatDataIncludedCard(context),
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

  Widget _buildDownloadCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themed(const Color(0xFFE2E8F0), AppDarkColors.border),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFEFF6FF),
                AppDarkColors.infoBg,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.cloud_download_outlined,
              color: context.themed(
                AppColors.primary,
                AppDarkColors.primaryForeground,
              ),
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Download Your Data',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.themed(
                const Color(0xFF0F172A),
                AppDarkColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Download a readable PDF summary or a complete ZIP archive (PDF, JSON & CSV) of your account and linked children.',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13,
              height: 1.45,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _isDownloading
                  ? null
                  : () => _handleDataDownloadRequest(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.themed(
                  AppColors.primary,
                  AppDarkColors.primary,
                ),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                _isDownloading
                    ? (_activeFormat == ParentDataExportFormat.zip
                          ? 'Preparing ZIP archive...'
                          : 'Creating readable PDF...')
                    : 'Request Data Download',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteAccountCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themed(
            const Color(0xFFFEE2E2),
            AppDarkColors.error.withValues(alpha: 0.35),
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFFEF2F2),
                AppDarkColors.errorBg,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              color: context.themed(
                const Color(0xFFDC2626),
                AppDarkColors.error,
              ),
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Delete Account',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.themed(
                const Color(0xFF991B1B),
                AppDarkColors.error,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Permanently delete your account and all associated data. This action cannot be undone.',
            style: GoogleFonts.hankenGrotesk(
              fontSize: 13,
              height: 1.45,
              color: context.themed(
                const Color(0xFF64748B),
                AppDarkColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => _handleDeleteAccountConfirmation(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.themed(
                  const Color(0xFFFEE2E2),
                  AppDarkColors.errorBg,
                ),
                foregroundColor: context.themed(
                  const Color(0xFFDC2626),
                  AppDarkColors.error,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(
                    color: context.themed(
                      const Color(0xFFFCA5A5),
                      AppDarkColors.error.withValues(alpha: 0.45),
                    ),
                    width: 0.8,
                  ),
                ),
              ),
              child: Text(
                'Delete My Account',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: context.themed(
                    const Color(0xFFDC2626),
                    AppDarkColors.error,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatDataIncludedCard(BuildContext context) {
    final items = [
      'Profile information & credentials',
      'Child/Student links and verified ward accounts',
      'Class attendance, schedule, and participation progress',
      'Assignments, submissions, and teacher feedback',
      'Communication logs and notification preferences',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.themed(
          const Color(0xFFF8FAFC),
          AppDarkColors.surfaceSecondary,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themed(const Color(0xFFE2E8F0), AppDarkColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: context.themed(
                  const Color(0xFF1D4ED8),
                  AppDarkColors.primaryForeground,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'What data is included?',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.themed(
                    const Color(0xFF0F172A),
                    AppDarkColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: GoogleFonts.hankenGrotesk(
                      color: context.themed(
                        const Color(0xFF3B82F6),
                        AppDarkColors.primaryForeground,
                      ),
                      fontSize: 16,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 13,
                        color: context.themed(
                          const Color(0xFF475569),
                          AppDarkColors.textSecondary,
                        ),
                        height: 1.4,
                      ),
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

  Future<void> _handleDataDownloadRequest(BuildContext context) async {
    final format = await _showExportChoiceSheet(context);
    if (format == null || !mounted) return;

    setState(() {
      _isDownloading = true;
      _activeFormat = format;
    });
    try {
      final export = await _collectParentExport();
      final directory = await getApplicationDocumentsDirectory();
      final exportDirectory = Directory('${directory.path}/TrueLern Exports');
      await exportDirectory.create(recursive: true);
      final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(
        ':',
        '-',
      );

      if (format == ParentDataExportFormat.pdf) {
        final pdfBytes = _exportService.buildSummaryPdf(export);
        final file = File(
          '${exportDirectory.path}/truelern_account_summary_$stamp.pdf',
        );
        await file.writeAsBytes(pdfBytes, flush: true);
        if (!mounted) return;
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(
            content: const Text('Readable PDF summary saved.'),
            action: SnackBarAction(
              label: 'Share / Open',
              onPressed: () {
                OpenFilex.open(file.path, type: 'application/pdf');
              },
            ),
          ),
        );
        await Navigator.of(this.context).push<void>(
          MaterialPageRoute(
            builder: (_) => CertificatePdfViewerScreen(
              filePath: file.path,
              title: 'Account Data Summary',
            ),
          ),
        );
      } else {
        final zipBytes = _exportService.buildCompleteArchiveZip(export);
        final file = File(
          '${exportDirectory.path}/truelern_complete_data_$stamp.zip',
        );
        await file.writeAsBytes(zipBytes, flush: true);
        final result = await OpenFilex.open(
          file.path,
          type: 'application/zip',
        );
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(this.context);
        if (result.type == ResultType.noAppToOpen) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                'No app can open ZIP files on this device. Saved at ${file.path}',
              ),
            ),
          );
        } else if (result.type != ResultType.done) {
          messenger.showSnackBar(
            SnackBar(content: Text('ZIP archive saved at ${file.path}')),
          );
        } else {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Complete data archive (ZIP) is ready.'),
            ),
          );
        }
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(this.context)
          .showSnackBar(SnackBar(content: Text('Data export failed: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _activeFormat = null;
        });
      }
    }
  }

  Future<ParentDataExportFormat?> _showExportChoiceSheet(
    BuildContext context,
  ) {
    return AppMotion.showSmoothBottomSheet<ParentDataExportFormat>(
      context: context,
      builder: (sheetContext) {
        var selected = ParentDataExportFormat.pdf;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Download Your Data',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: ctx.themed(
                          const Color(0xFF0F172A),
                          AppDarkColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Choose the format that works best for you.',
                      style: GoogleFonts.hankenGrotesk(
                        fontSize: 13.5,
                        color: ctx.themed(
                          const Color(0xFF64748B),
                          AppDarkColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildExportOptionTile(
                      ctx,
                      icon: Icons.picture_as_pdf_rounded,
                      title: 'Readable Summary (PDF)',
                      description:
                          'Best for viewing, printing, or saving your notes and certificates.',
                      badge: 'Recommended',
                      selected: selected == ParentDataExportFormat.pdf,
                      onTap: () => setSheetState(
                        () => selected = ParentDataExportFormat.pdf,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildExportOptionTile(
                      ctx,
                      icon: Icons.folder_zip_outlined,
                      title: 'Complete Data Archive (ZIP)',
                      description:
                          'Includes readable pages plus raw data files (JSON/CSV) for transferring to another app.',
                      selected: selected == ParentDataExportFormat.zip,
                      onTap: () => setSheetState(
                        () => selected = ParentDataExportFormat.zip,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(selected),
                        style: FilledButton.styleFrom(
                          backgroundColor: ctx.themed(
                            AppColors.primary,
                            AppDarkColors.primary,
                          ),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          selected == ParentDataExportFormat.pdf
                              ? 'Download PDF Summary'
                              : 'Download ZIP Archive',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExportOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    String? badge,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final accent = context.themed(
      AppColors.primary,
      AppDarkColors.primaryForeground,
    );
    final borderColor = selected
        ? accent
        : context.themed(const Color(0xFFE2E8F0), AppDarkColors.border);
    final bgColor = selected
        ? context.themed(const Color(0xFFEFF6FF), AppDarkColors.infoBg)
        : context.themed(Colors.white, AppDarkColors.surfaceSecondary);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: selected ? 1.8 : 1.0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? accent.withValues(alpha: 0.14)
                    : context.themed(
                        const Color(0xFFF1F5F9),
                        AppDarkColors.surface,
                      ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: selected
                    ? accent
                    : context.themed(
                        const Color(0xFF475569),
                        AppDarkColors.textSecondary,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.themed(
                            const Color(0xFF0F172A),
                            AppDarkColors.textPrimary,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.themed(
                              const Color(0xFFDBEAFE),
                              AppDarkColors.primaryTonal,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 12.8,
                      height: 1.4,
                      color: context.themed(
                        const Color(0xFF475569),
                        AppDarkColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected
                  ? accent
                  : context.themed(
                      const Color(0xFF94A3B8),
                      AppDarkColors.textMuted,
                    ),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds one portable JSON document from the authenticated parent scope.
  /// Each child request is isolated so one unavailable optional endpoint does
  /// not prevent the parent from receiving the rest of their export.
  Future<Map<String, dynamic>> _collectParentExport() async {
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authRepositoryProvider);
    final errors = <String, String>{};

    Future<dynamic> get(String key, String path) async {
      try {
        final response = await api.get<dynamic>(path);
        return response.data;
      } catch (error) {
        errors[key] = error.toString().replaceAll('Exception: ', '');
        return null;
      }
    }

    dynamic parent;
    try {
      parent = await auth.getCurrentParentContext();
    } catch (error) {
      errors['parent'] = error.toString().replaceAll('Exception: ', '');
    }

    final rawChildren = await get('children', '/parent/children');
    final children = _unwrapCollection(rawChildren);
    final childIds = <String>[];
    for (final child in children) {
      if (child is! Map) continue;
      final id =
          (child['studentId'] ??
                  child['student_id'] ??
                  child['id'] ??
                  child['_id'] ??
                  (child['student'] is Map
                      ? child['student']['studentId'] ?? child['student']['_id']
                      : child['student']))
              ?.toString();
      if (id != null && id.isNotEmpty && !childIds.contains(id)) {
        childIds.add(id);
      }
    }

    if (childIds.isEmpty) {
      final state = ref.read(childrenControllerProvider);
      if (state is ChildrenLoaded) {
        childIds.addAll(state.children.map((child) => child.studentId));
      }
    }

    final childExports = <Map<String, dynamic>>[];
    for (final childId in childIds) {
      final prefix = 'children.$childId';
      final results = await Future.wait<dynamic>([
        get('$prefix.dashboard', '/parent/children/$childId/dashboard'),
        get('$prefix.attendance', '/parent/children/$childId/attendance'),
        get('$prefix.assignments', '/parent/children/$childId/assignments'),
        get('$prefix.certificates', '/parent/children/$childId/certificates'),
        get('$prefix.finance', '/parent/children/$childId/finance'),
        get('$prefix.demo', '/parent/demo?studentId=$childId'),
        get('$prefix.status', '/parent/status?studentId=$childId'),
      ]);
      childExports.add({
        'studentId': childId,
        'profile': children.cast<dynamic>().where((item) {
          return item is Map &&
              (item['studentId']?.toString() == childId ||
                  item['id']?.toString() == childId ||
                  item['_id']?.toString() == childId);
        }).firstOrNull,
        'dashboard': results[0],
        'attendance': results[1],
        'assignments': results[2],
        'certificates': results[3],
        'finance': results[4],
        'demo': results[5],
        'enrollmentStatus': results[6],
      });
    }

    final accountResults = await Future.wait<dynamic>([
      get('notifications', '/parent/notifications'),
      get('demos', '/parent/demo'),
    ]);
    final notifications = accountResults[0];
    final parentDemos = accountResults[1];
    return {
      'exportVersion': '1.0',
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'scope': 'authenticated parent and linked students',
      'parent': parent,
      'children': childExports,
      'demos': parentDemos,
      'notifications': notifications,
      if (errors.isNotEmpty) 'unavailableEndpoints': errors,
    };
  }

  List<dynamic> _unwrapCollection(dynamic value) {
    if (value is List) return value;
    if (value is! Map) return const <dynamic>[];
    final data = value['data'];
    if (data is List) return data;
    if (data is Map && data['children'] is List) {
      return data['children'] as List<dynamic>;
    }
    if (value['children'] is List) return value['children'] as List<dynamic>;
    return const <dynamic>[];
  }

  Future<void> _handleDeleteAccountConfirmation(BuildContext context) async {
    Map<String, dynamic>? precheck;
    try {
      precheck = await ref
          .read(authRepositoryProvider)
          .getAccountDeletionPrecheck();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          SnackBar(content: Text('Could not verify account deletion: $error')),
        );
      }
      return;
    }
    if (!mounted) return;
    final data = precheck['data'];
    final details = data is Map<String, dynamic> ? data : precheck;
    final eligible = details['eligible'] == true;
    final blockers = details['blockers'];
    final blockerText = blockers is List && blockers.isNotEmpty
        ? '\n\n${blockers.map((item) => '• $item').join('\n')}'
        : '';
    final phraseController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: this.context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete TrueLern Account?',
          style: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eligible
                    ? 'This permanently deletes your account and cannot be undone.'
                    : 'The server currently does not allow deletion for this account.$blockerText',
                style: GoogleFonts.hankenGrotesk(fontSize: 13.5, height: 1.45),
              ),
              if (eligible) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: phraseController,
                  decoration: const InputDecoration(
                    labelText: 'Type DELETE to confirm',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (if required)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          if (eligible)
            ElevatedButton(
              onPressed: () => Navigator.pop(
                ctx,
                phraseController.text.trim().toUpperCase() == 'DELETE',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete account'),
            ),
          if (!eligible)
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Close'),
            ),
        ],
      ),
    );
    final password = passwordController.text;
    phraseController.dispose();
    passwordController.dispose();
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(authRepositoryProvider)
          .deleteAccount(confirmPhrase: 'DELETE', password: password);
      await ref.read(authControllerProvider.notifier).logout();
      if (mounted) {
        ScaffoldMessenger.of(this.context).showSnackBar(
          const SnackBar(content: Text('Account deleted successfully.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text('Account deletion failed: $error')),
      );
    }
  }
}
