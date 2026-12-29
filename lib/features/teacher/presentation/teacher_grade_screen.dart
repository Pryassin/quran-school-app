import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/grade_format.dart';
import '../../../core/widgets/app_button_page.dart';
import '../../../core/widgets/app_form_error.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/student_homework.dart';
import '../providers/teacher_homework_provider.dart';
import 'widgets/group_homework_view.dart';

/// Grade and feedback for one homework, from the Figma frame "HW Feedback".
class TeacherGradeScreen extends StatelessWidget {
  final String groupId;
  final String homeworkId;

  const TeacherGradeScreen({
    super.key,
    required this.groupId,
    required this.homeworkId,
  });

  @override
  Widget build(BuildContext context) => GroupHomeworkView(
    groupId: groupId,
    homeworkId: homeworkId,
    onBack: () => context.go('/teacher/homework/$groupId/$homeworkId'),
    builder: (homework) => _GradeForm(groupId: groupId, homework: homework),
  );
}

class _GradeForm extends ConsumerStatefulWidget {
  final String groupId;

  /// Its grade and feedback are filled in when it has them already.
  final StudentHomework homework;

  const _GradeForm({required this.groupId, required this.homework});

  @override
  ConsumerState<_GradeForm> createState() => _GradeFormState();
}

class _GradeFormState extends ConsumerState<_GradeForm> {
  late final _grade = TextEditingController(
    text: switch (widget.homework.grade) {
      final grade? => formatGrade(grade),
      null => '',
    },
  );
  late final _feedback = TextEditingController(text: widget.homework.remarks);

  bool _isSaving = false;
  bool _isGradeWrong = false;
  String? _error;

  @override
  void dispose() {
    _grade.dispose();
    _feedback.dispose();
    super.dispose();
  }

  void _showError(String? message, {bool grade = false}) => setState(() {
    _error = message;
    _isGradeWrong = grade;
  });

  /// Hides the error once the teacher corrects something.
  void _onChanged(String _) {
    if (_error != null) _showError(null);
  }

  Future<void> _submit() async {
    final grade = parseGrade(_grade.text);
    if (grade == null) {
      _showError(t('Enter a grade from 0 to 100.'), grade: true);
      return;
    }

    FocusScope.of(context).unfocus();
    _showError(null);
    setState(() => _isSaving = true);
    try {
      await ref.read(gradeHomeworkProvider)(
        widget.groupId,
        widget.homework.id,
        grade: grade,
        remarks: _feedback.text.trim(),
      );
      if (mounted) context.go('/teacher/homework-graded/${widget.groupId}');
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showError(
        error.isConnectionProblem
            ? t("Can't connect. Check your internet and try again.")
            : t('Could not save your evaluation. Try again.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppButtonPage(
      button: AppWideButton(
        label: t('Submit'),
        onPressed: _submit,
        isLoading: _isSaving,
      ),
      children: [
        Text(t('Grade & Feedback'), style: AppTypography.heading),
        const SizedBox(height: 8),
        Text(
          t("Please share your thoughts about the student's work"),
          style: AppTypography.loginSubtitle,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: t('Grade'),
          hint: t('Enter a grade from 0 to 100'),
          color: AppColors.background,
          controller: _grade,
          enabled: !_isSaving,
          hasError: _isGradeWrong,
          maxLength: 5,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: _onChanged,
        ),
        const SizedBox(height: 24),
        AppTextField(
          label: t('Feedback'),
          hint: t('Enter your comment...'),
          lines: 9,
          color: AppColors.feedbackBg,
          controller: _feedback,
          enabled: !_isSaving,
          maxLength: 2000,
          onChanged: _onChanged,
        ),
        AppFormError(_error),
      ],
    );
  }
}
