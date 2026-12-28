import 'package:flutter/material.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/widgets/app_wide_button.dart';
import '../../../../shared/models/teacher_group.dart';

/// Asks which of [others], the other subjects of the class of [marked], get
/// the same attendance. Empty when the teacher wants none. Not in Figma.
Future<List<TeacherGroup>> showCopyAttendanceDialog(
  BuildContext context, {
  required TeacherGroup marked,
  required List<TeacherGroup> others,
}) async =>
    await showDialog<List<TeacherGroup>>(
      context: context,
      builder: (_) => _CopyAttendanceDialog(marked: marked, others: others),
    ) ??
    const [];

class _CopyAttendanceDialog extends StatefulWidget {
  final TeacherGroup marked;
  final List<TeacherGroup> others;

  const _CopyAttendanceDialog({required this.marked, required this.others});

  @override
  State<_CopyAttendanceDialog> createState() => _CopyAttendanceDialogState();
}

class _CopyAttendanceDialogState extends State<_CopyAttendanceDialog> {
  late final _chosen = {...widget.others};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t('Same attendance for your other subjects?'),
              textAlign: TextAlign.center,
              style: AppTypography.stateTitle,
            ),
            const SizedBox(height: 8),
            Text(
              t('{subject} is saved. Choose what else to mark in {group}.', {
                'subject': widget.marked.subjectName,
                'group': widget.marked.className,
              }),
              textAlign: TextAlign.center,
              style: AppTypography.listBody,
            ),
            const SizedBox(height: 8),
            for (final group in widget.others)
              CheckboxListTile(
                title: Text(group.subjectName, style: AppTypography.field),
                value: _chosen.contains(group),
                activeColor: AppColors.greenFill,
                checkColor: Colors.white,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (isChosen) => setState(
                  () => isChosen! ? _chosen.add(group) : _chosen.remove(group),
                ),
              ),
            const SizedBox(height: 8),
            AppWideButton(
              label: t('Save'),
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.pop(context, [
                      for (final group in widget.others)
                        if (_chosen.contains(group)) group,
                    ]),
            ),
            AppTextLink(
              label: t('No, only {subject}', {
                'subject': widget.marked.subjectName,
              }),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
