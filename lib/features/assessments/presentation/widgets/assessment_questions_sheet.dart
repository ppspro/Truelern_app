import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/assessment_question_entity.dart';

/// Modal bottom sheet displaying verified questions for an assessment.
///
/// Backed by GET /api/assessments/:assessmentId/questions (Parent & Student supported).
class AssessmentQuestionsSheet extends StatelessWidget {
  const AssessmentQuestionsSheet({
    super.key,
    required this.assessmentTitle,
    required this.questions,
    required this.isLoading,
  });

  final String assessmentTitle;
  final List<AssessmentQuestionEntity> questions;
  final bool isLoading;

  static void show(
    BuildContext context, {
    required String assessmentTitle,
    required List<AssessmentQuestionEntity> questions,
    required bool isLoading,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AssessmentQuestionsSheet(
        assessmentTitle: assessmentTitle,
        questions: questions,
        isLoading: isLoading,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: context.themed(
                const Color(0xFFE2E8F0),
                AppDarkColors.borderMedium,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assessment Questions',
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        assessmentTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 22),
                  color: context.appColors.textSecondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: context.themed(
              const Color(0xFFF1F5F9),
              AppDarkColors.border,
            ),
          ),

          // Body
          Expanded(
            child: isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: context.appColors.brandForeground,
                    ),
                  )
                : questions.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.help_outline_rounded,
                            size: 48,
                            color: context.appColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Questions Available',
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: context.appColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Questions have not been published for this assessment yet.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 13,
                              color: context.appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: questions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final q = questions[index];
                      return _buildQuestionCard(context, index + 1, q);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    int index,
    AssessmentQuestionEntity question,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.themed(
          const Color(0xFFFAF8FF),
          AppDarkColors.surfaceSecondary,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.themed(
            const Color(0xFFEDEDF9),
            AppDarkColors.border,
          ),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.themed(
                    AppColors.primary,
                    AppDarkColors.primary,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Q$index',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (question.type != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFE0E7FF),
                      AppDarkColors.infoBg,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    question.type!,
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.brandForeground,
                    ),
                  ),
                ),
              ],
              if (question.difficultyLevel != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFF1F5F9),
                      AppDarkColors.surfaceElevated,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    question.difficultyLevel!.toUpperCase(),
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (question.marks != null)
                Text(
                  '${question.marks} ${question.marks == 1 ? "Mark" : "Marks"}',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.themed(
                      AppColors.primaryLight,
                      AppDarkColors.primaryForeground,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question.questionText,
            style: GoogleFonts.hankenGrotesk(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: context.appColors.textPrimary,
              height: 1.4,
            ),
          ),
          if (question.options.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              children: List.generate(question.options.length, (optIndex) {
                final optChar = String.fromCharCode(65 + optIndex);
                final optionText = question.options[optIndex];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.themed(
                        Colors.white,
                        AppDarkColors.surface,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.themed(
                          const Color(0xFFE2E8F0),
                          AppDarkColors.border,
                        ),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$optChar. ',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.appColors.brandForeground,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            optionText,
                            style: GoogleFonts.hankenGrotesk(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
