import '../../../shared/models/assignment_model.dart';
import '../../../shared/models/homework_draft.dart';

/// Loads assignments and sends homework.
// TODO: Replace the sample data with calls to the API. The API accepts one
// file per assignment, while the design has text, a PDF and several photos.
class StudentAssignmentsRepository {
  final _assignments = [..._sampleAssignments];

  Future<List<StudentAssignment>> getAssignments() async => [..._assignments];

  Future<void> submitHomework(String assignmentId, HomeworkDraft draft) async {
    // Stands in for the upload time.
    await Future<void>.delayed(const Duration(seconds: 1));
    final index = _assignments.indexWhere((item) => item.id == assignmentId);
    if (index < 0) throw StateError('Assignment not found');
    _assignments[index] = _assignments[index].copyWith(
      fileUrl: 'sample://submitted-homework',
    );
  }
}

// The Tajweed entries copy the Figma design, including its line breaks.
final _sampleAssignments = [
  _sample(
    id: 'a1',
    title: 'Arabic Verb Conjugation Worksheet',
    description:
        'Complete pages 14–15 from the workbook and upload a clear photo.',
    subjectName: 'Arabic',
    dueDate: DateTime(2026, 2, 3),
  ),
  _sample(
    id: 'a2',
    title: 'Five Pillars Summary',
    description: 'Write a short one-page summary of the Five Pillars of Islam.',
    subjectName: 'FiQh',
    dueDate: DateTime(2026, 1, 20),
    fileUrl: '/uploads/five_pillars.pdf',
    grade: 90,
    remarks: 'Clear structure and great effort.',
  ),
  _sample(
    id: 'a3',
    title: 'Hadith on Intentions',
    description: 'Memorize the hadith and write down three lessons from it.',
    subjectName: 'Hadith',
    dueDate: DateTime(2026, 2, 5),
  ),
  _tajweed(id: 'a4'),
  _tajweed(id: 'a5'),
  _tajweed(id: 'a6', fileUrl: '/uploads/tajweed_1.pdf'),
  _tajweed(id: 'a7', fileUrl: '/uploads/tajweed_2.pdf'),
  _sample(
    id: 'a8',
    title: 'Surah Al-Mulk Memorization (1–10)',
    description:
        'Review verses 1 to 10 and submit a written reflection or PDF notes.',
    subjectName: 'Quran',
    dueDate: DateTime(2026, 2, 8),
  ),
];

StudentAssignment _tajweed({required String id, String? fileUrl}) => _sample(
  id: id,
  title: 'Tajweed Essentials',
  description:
      'Read Surat Al-Fātiḥah and Surat Al-\n'
      'Ikhlāṣ carefully and identify the Tajweed\n'
      'rules you have learned.\n'
      '\n'
      'What to Do:\n'
      ' 1. Write the names of the Tajweed rules found '
      'in each verse (Makharij, Madd, Qalqalah, etc.).\n'
      '\n'
      ' 2. Highlight or underline the letters where each rule applies.\n'
      '\n'
      ' 3. Briefly explain why the rule is used\n'
      '(1–2 lines).\n'
      '\n'
      'Deadline:\n'
      'Before the next class.\n'
      '\n'
      'Note from Teacher:\n'
      'Focus on understanding the rules, not speed. Accuracy matters.',
  attachments: const [
    AssignmentAttachment(name: 'Homework.pdf', url: '/files/homework.pdf'),
    AssignmentAttachment(name: 'Homework.img', url: '/files/homework.img'),
  ],
  subjectName: 'Tajweed',
  dueDate: DateTime(2026, 1, 27),
  fileUrl: fileUrl,
);

StudentAssignment _sample({
  required String id,
  required String title,
  required String description,
  required String subjectName,
  required DateTime dueDate,
  List<AssignmentAttachment> attachments = const [],
  String? fileUrl,
  double? grade,
  String? remarks,
}) => StudentAssignment(
  id: id,
  allocationId: 'alloc-$id',
  title: title,
  description: description,
  subjectName: subjectName,
  className: 'Level 1 - A',
  teacherName: 'Dr. Mohamed Abdelli',
  teacherPhoto: 'assets/images/teacher_sample.png',
  dueDate: dueDate,
  attachments: attachments,
  fileUrl: fileUrl,
  grade: grade,
  remarks: remarks,
);
