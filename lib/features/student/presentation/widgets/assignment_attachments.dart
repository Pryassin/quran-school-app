import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/assignment_model.dart';

/// Files the teacher added to an assignment. Figma: 72 x 54 tiles, radius 6.
// TODO: Open the file on tap once the API provides teacher files
class AssignmentAttachments extends StatelessWidget {
  final List<AssignmentAttachment> attachments;

  const AssignmentAttachments({super.key, required this.attachments});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final attachment in attachments) _Tile(attachment: attachment),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final AssignmentAttachment attachment;

  const _Tile({required this.attachment});

  @override
  Widget build(BuildContext context) {
    // The extension goes on its own line, as in Figma.
    final name = attachment.name;
    final dot = name.lastIndexOf('.');
    final base = dot < 0 ? name : name.substring(0, dot + 1);
    final extension = dot < 0 ? '' : name.substring(dot + 1);

    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: MediaQuery.textScalerOf(context).scale(72),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.attachmentBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              base,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.attachment,
            ),
            Text(extension, maxLines: 1, style: AppTypography.attachment),
            const SizedBox(height: 10),
            Row(
              children: [
                SvgPicture.asset(
                  attachment.isPdf
                      ? 'assets/icons/file_pdf.svg'
                      : 'assets/icons/file_image.svg',
                  width: 12,
                  height: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  attachment.isPdf ? 'PDF' : 'IMG',
                  style: AppTypography.attachment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
