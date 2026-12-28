import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_screen_header.dart';
import '../models/homework_draft.dart';
import '../providers/homework_draft_provider.dart';
import '../widgets/answer_text_controller.dart';
import '../widgets/answer_toolbar.dart';

/// Writes the text of a homework or of its instructions, from the Figma frame
/// "Text Editor". The text is saved to the draft when the person goes back.
class HomeworkEditorScreen extends ConsumerStatefulWidget {
  final String draftId;

  /// Shown while there is no text.
  final String? hint;

  const HomeworkEditorScreen({super.key, required this.draftId, this.hint});

  @override
  ConsumerState<HomeworkEditorScreen> createState() =>
      _HomeworkEditorScreenState();
}

class _HomeworkEditorScreenState extends ConsumerState<HomeworkEditorScreen> {
  late final WrittenAnswer _initial = ref
      .read(homeworkDraftProvider(widget.draftId))
      .answer;
  late final _title = TextEditingController(text: _initial.title);
  late final _body = AnswerTextController(_initial);
  late TextAlign _align = _initial.align;

  void _save() {
    ref
        .read(homeworkDraftProvider(widget.draftId).notifier)
        .setAnswer(
          WrittenAnswer(
            title: _title.text,
            text: _body.text,
            styles: _body.styles,
            align: _align,
          ),
        );
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: AppBackButton(onPressed: () => context.pop()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _title,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      WrittenAnswer.maxTitleLength,
                    ),
                  ],
                  autofocus: _initial.isEmpty,
                  style: AppTypography.editorTitle,
                  cursorColor: AppColors.navSelected,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    t('Title'),
                    AppTypography.editorTitle,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: TextField(
                  controller: _body,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      WrittenAnswer.maxTextLength,
                    ),
                  ],
                  expands: true,
                  maxLines: null,
                  textAlign: _align,
                  textAlignVertical: TextAlignVertical.top,
                  style: AppTypography.editorBody,
                  cursorColor: AppColors.navSelected,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.multiline,
                  decoration:
                      _decoration(
                        widget.hint ?? t('Answer'),
                        AppTypography.editorBody,
                      ).copyWith(
                        // The field keeps 3 px free for the cursor, so 13 + 3 = 16.
                        contentPadding: const EdgeInsets.only(
                          left: 16,
                          right: 13,
                        ),
                      ),
                ),
              ),
              Padding(
                // Figma: 8 px above the keyboard. The bar's touch area adds
                // 8 px above and below the pill.
                padding: const EdgeInsets.only(left: 16),
                child: AnswerToolbar(
                  controller: _body,
                  align: _align,
                  onAlignChanged: (value) => setState(() => _align = value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static InputDecoration _decoration(String hint, TextStyle style) =>
      InputDecoration.collapsed(
        hintText: hint,
        hintStyle: style.copyWith(color: AppColors.textSubtle),
      );
}
