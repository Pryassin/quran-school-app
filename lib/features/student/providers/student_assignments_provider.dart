import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/assignment_model.dart';

// TODO: Replace the sample assignments with data from the API
final studentAssignmentsProvider = Provider<List<StudentAssignment>>((ref) {
  final now = DateTime.now();
  return [
    StudentAssignment(
      id: 'a1',
      allocationId: 'alloc-1',
      title: 'Surah Al-Mulk Memorization (1–10)',
      description:
          'Review verses 1 to 10 and submit a written reflection or PDF notes.',
      subjectName: 'Quran',
      className: 'Level 1 - A',
      dueDate: now.add(const Duration(days: 2)),
    ),
    StudentAssignment(
      id: 'a2',
      allocationId: 'alloc-2',
      title: 'Arabic Verb Conjugation Worksheet',
      description:
          'Complete pages 14–15 from the workbook and upload a clear photo.',
      subjectName: 'Arabic',
      className: 'Level 1 - A',
      dueDate: now.add(const Duration(days: 5)),
    ),
    StudentAssignment(
      id: 'a3',
      allocationId: 'alloc-3',
      title: 'Five Pillars Summary',
      description:
          'Write a short one-page summary of the Five Pillars of Islam.',
      subjectName: 'Islamic Ed',
      className: 'Level 1 - A',
      dueDate: now.subtract(const Duration(days: 3)),
      fileUrl: '/uploads/five_pillars.pdf',
      grade: 18,
      remarks: 'Clear structure and great effort.',
    ),
  ];
});
