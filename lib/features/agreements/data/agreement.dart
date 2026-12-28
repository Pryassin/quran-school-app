/// What a parent decided about one child.
enum AgreementStatus { waiting, agreed, refused, withdrawn }

/// A child of the logged in parent, and the newest decision about it.
class Agreement {
  /// Null when nothing was decided yet.
  final String? id;

  /// Null when the school did not open an account yet.
  final String? studentId;
  final String childName;
  final AgreementStatus status;

  /// Who decided: not always the logged in parent.
  final String? parentName;
  final DateTime? decidedAt;
  final int? textVersion;
  final String? language;

  /// The parent was never asked, or the text has changed since.
  final bool mustAnswer;

  const Agreement({
    required this.id,
    required this.studentId,
    required this.childName,
    required this.status,
    required this.parentName,
    required this.decidedAt,
    required this.textVersion,
    required this.language,
    required this.mustAnswer,
  });

  factory Agreement.fromJson(Map<String, dynamic> json) => Agreement(
    id: json['id'] as String?,
    studentId: json['studentId'] as String?,
    childName: json['childName'] as String? ?? '',
    status: switch (json['status']) {
      'Agreed' => AgreementStatus.agreed,
      'Refused' => AgreementStatus.refused,
      'Withdrawn' => AgreementStatus.withdrawn,
      _ => AgreementStatus.waiting,
    },
    parentName: json['parentName'] as String?,
    decidedAt: switch (json['decidedAt']) {
      final String date => DateTime.parse(date).toLocal(),
      _ => null,
    },
    textVersion: json['textVersion'] as int?,
    language: json['language'] as String?,
    mustAnswer: json['mustAnswer'] as bool,
  );

  bool get isAgreed => status == AgreementStatus.agreed;
  bool get hasAccount => studentId != null;
  String get firstName => firstNameOf(childName);

  static String firstNameOf(String name) =>
      name.trim().split(RegExp(r'\s+')).first;
}

/// Everything the logged in parent decided.
class MyAgreements {
  /// Whether the parent ever agreed or refused.
  final bool hasAnswered;

  /// Whether the last answer was a refusal, without a child.
  final bool hasRefused;
  final List<Agreement> children;

  const MyAgreements({
    required this.hasAnswered,
    required this.hasRefused,
    required this.children,
  });

  factory MyAgreements.fromJson(Map<String, dynamic> json) => MyAgreements(
    hasAnswered: json['hasAnswered'] as bool,
    hasRefused: json['hasRefused'] as bool,
    children: [
      for (final item in json['children'] as List<dynamic>)
        Agreement.fromJson(item as Map<String, dynamic>),
    ],
  );

  /// The first child the parent still has to answer for.
  Agreement? get nextQuestion =>
      children.where((child) => child.mustAnswer).firstOrNull;
}
