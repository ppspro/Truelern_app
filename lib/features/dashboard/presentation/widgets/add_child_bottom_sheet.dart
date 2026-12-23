import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../../data/models/add_child_request_dto.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../controllers/children_controller.dart';

/// Opens the shared Add / Link Child modal bottom sheet.
Future<void> showAddChildModal(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const AddChildBottomSheet(),
  );
}

/// Modal bottom sheet for linking/adding a child via POST /api/parent/children.
class AddChildBottomSheet extends ConsumerStatefulWidget {
  const AddChildBottomSheet({super.key});

  @override
  ConsumerState<AddChildBottomSheet> createState() =>
      _AddChildBottomSheetState();
}

class _AddChildBottomSheetState extends ConsumerState<AddChildBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _studentCodeController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  String _gender = 'male';
  String _relationship = 'guardian';
  DateTime? _selectedDob;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _studentCodeController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(now.year - 10, now.month, now.day),
      firstDate: DateTime(now.year - 25),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final dobStr = _selectedDob != null
          ? '${_selectedDob!.year.toString().padLeft(4, '0')}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}'
          : null;

      final req = AddChildRequestDto(
        studentCode: _studentCodeController.text.trim().isNotEmpty
            ? _studentCodeController.text.trim()
            : null,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        gender: _gender,
        relationshipType: _relationship,
        dateOfBirth: dobStr,
      );

      final newChild = await ref.read(addChildRepositoryProvider).addChild(req);
      await ref
          .read(childrenControllerProvider.notifier)
          .loadChildren(isRefresh: true);
      ref
          .read(childrenControllerProvider.notifier)
          .setActiveChild(newChild.studentId);

      final calculatedAge = newChild.age ??
          (_selectedDob != null
              ? DateTime.now().year - _selectedDob!.year
              : 8);
      ref.read(onboardingControllerProvider.notifier).updateChildDetails(
            childFirstName: newChild.firstName,
            childLastName: newChild.lastName ?? '',
            childName: newChild.displayName,
            childAge: calculatedAge,
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${newChild.displayName} has been added successfully!',
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.push(AppRoutePaths.onboardingInterests);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = e.toString().replaceFirst(
            RegExp(r'^Exception:\s*'),
            '',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.themed(Colors.white, AppDarkColors.surface),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'Add / Link Child',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.themed(
                    const Color(0xFF0F172A),
                    AppDarkColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Enter child details to link them to your parent account.',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  color: context.themed(
                    const Color(0xFF64748B),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.themed(
                      const Color(0xFFFFF1F2),
                      AppDarkColors.errorBg,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: context.themed(
                        const Color(0xFFFECDD3),
                        AppDarkColors.error,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: context.themed(
                          const Color(0xFFE11D48),
                          AppDarkColors.error,
                        ),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 13,
                            color: context.themed(
                              const Color(0xFF9F1239),
                              AppDarkColors.error,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Student Code (Optional)
              Text(
                'Student Code / Student ID (Optional)',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.themed(
                    const Color(0xFF334155),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: const Key('add_child_student_code_field'),
                controller: _studentCodeController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: 'e.g. STU-00008 (Leave blank if creating new)',
                  hintStyle: GoogleFonts.hankenGrotesk(
                    color: const Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF0037B1),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // First Name *
              Text(
                'First Name *',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.themed(
                    const Color(0xFF334155),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: const Key('add_child_first_name_field'),
                controller: _firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Enter first name',
                  hintStyle: GoogleFonts.hankenGrotesk(
                    color: const Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF0037B1),
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'First name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Last Name *
              Text(
                'Last Name *',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.themed(
                    const Color(0xFF334155),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: const Key('add_child_last_name_field'),
                controller: _lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Enter last name',
                  hintStyle: GoogleFonts.hankenGrotesk(
                    color: const Color(0xFF94A3B8),
                    fontSize: 14,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF0037B1),
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Last name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Relationship & Gender in a row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Relationship *',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.themed(
                              const Color(0xFF334155),
                              AppDarkColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: const Key('add_child_relationship_dropdown'),
                          initialValue: _relationship,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'guardian',
                              child: Text('Guardian'),
                            ),
                            DropdownMenuItem(
                              value: 'father',
                              child: Text('Father'),
                            ),
                            DropdownMenuItem(
                              value: 'mother',
                              child: Text('Mother'),
                            ),
                            DropdownMenuItem(
                              value: 'other',
                              child: Text('Other'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _relationship = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gender',
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.themed(
                              const Color(0xFF334155),
                              AppDarkColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: const Key('add_child_gender_dropdown'),
                          initialValue: _gender,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'male',
                              child: Text('Male'),
                            ),
                            DropdownMenuItem(
                              value: 'female',
                              child: Text('Female'),
                            ),
                            DropdownMenuItem(
                              value: 'other',
                              child: Text('Other'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _gender = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Date of Birth (Optional)
              Text(
                'Date of Birth (Optional)',
                style: GoogleFonts.hankenGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.themed(
                    const Color(0xFF334155),
                    AppDarkColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickDob,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: context.themed(
                        const Color(0xFFE2E8F0),
                        AppDarkColors.border,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: context.themed(
                          const Color(0xFF64748B),
                          AppDarkColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _selectedDob != null
                            ? '${_selectedDob!.year}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}'
                            : 'Select date of birth',
                        style: GoogleFonts.hankenGrotesk(
                          color: _selectedDob != null
                              ? context.themed(
                                  const Color(0xFF0F172A),
                                  AppDarkColors.textPrimary,
                                )
                              : const Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      if (_selectedDob != null)
                        GestureDetector(
                          onTap: () => setState(() => _selectedDob = null),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit & Cancel Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(
                          color: context.themed(
                            const Color(0xFFCBD5E1),
                            AppDarkColors.borderMedium,
                          ),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.hankenGrotesk(
                          color: context.themed(
                            const Color(0xFF475569),
                            AppDarkColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('add_child_submit_button'),
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0037B1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Add Child',
                              style: GoogleFonts.hankenGrotesk(
                                fontWeight: FontWeight.w600,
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
  }
}
