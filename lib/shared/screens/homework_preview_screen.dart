import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_button_page.dart';
import '../../core/widgets/app_messenger.dart';
import '../../core/widgets/app_screen_header.dart';
import '../../core/widgets/app_wide_button.dart';
import '../models/homework_draft.dart';
import '../models/homework_exception.dart';
import '../providers/homework_draft_provider.dart';
import '../widgets/homework_files_editor.dart';

/// Last check before sending, from the Figma frames "HW Submission preview"
/// and "Assignment preview".
class HomeworkPreviewScreen extends ConsumerStatefulWidget {
  final String draftId;

  /// What is above the files.
  final Widget fields;

  /// Says what is still missing. Null when the draft can be sent.
  final String? Function(HomeworkDraft draft) findProblem;

  /// Sends the draft. Throws a [HomeworkException] when it fails.
  final Future<void> Function() onSubmit;
  final VoidCallback onSent;

  /// Wraps the content, for example to hide it when it is too late to send.
  final Widget Function(Widget header, Widget content) layout;

  const HomeworkPreviewScreen({
    super.key,
    required this.draftId,
    required this.fields,
    required this.findProblem,
    required this.onSubmit,
    required this.onSent,
    this.layout = _column,
  });

  static Widget _column(Widget header, Widget content) => Column(
    children: [
      header,
      Expanded(child: content),
    ],
  );

  @override
  ConsumerState<HomeworkPreviewScreen> createState() =>
      _HomeworkPreviewScreenState();
}

class _HomeworkPreviewScreenState extends ConsumerState<HomeworkPreviewScreen> {
  bool _isSubmitting = false;

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final problem = widget.findProblem(
      ref.read(homeworkDraftProvider(widget.draftId)),
    );
    if (problem != null) {
      messenger.showMessage(problem);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit();
      if (mounted) widget.onSent();
    } on HomeworkException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showMessage(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // Nothing can be changed while the homework is being sent.
          child: AbsorbPointer(
            absorbing: _isSubmitting,
            child: widget.layout(
              AppScreenHeader(title: t('Preview'), onBack: () => context.pop()),
              AppButtonPage(
                button: AppWideButton(
                  label: t('Submit'),
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                children: [
                  widget.fields,
                  const SizedBox(height: 32),
                  HomeworkFilesEditor(draftId: widget.draftId),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
