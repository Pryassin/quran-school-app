import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_format.dart';
import '../models/attendance_model.dart';
import 'attendance_card.dart';

/// Classes under the name of their month. The current month has no name, as
/// in Figma.
class AttendanceList extends StatelessWidget {
  final List<AttendanceRecord> records;

  /// Above the first class.
  final Widget? header;

  const AttendanceList({super.key, required this.records, this.header});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        final month = formatMonth(record.date);
        final previousMonth = formatMonth(
          index == 0 ? DateTime.now() : records[index - 1].date,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (index == 0) ?header,
            if (month != previousMonth)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  month,
                  style: AppTypography.cardMeta.copyWith(
                    color: AppColors.assignmentText,
                  ),
                ),
              ),
            AttendanceCard(record: record),
          ],
        );
      },
    );
  }
}
