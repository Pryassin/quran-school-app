import 'package:dio/dio.dart';

import '../../../core/l10n/app_language.dart';
import 'agreement.dart';

/// The version of the text in agreement_text_card.dart. When that text says
/// something new, raise it here and in AgreementDecision.cs of the backend:
/// parents are then asked again.
const agreementTextVersion = 1;

/// Reads and sends the decisions of the logged in parent. The backend checks
/// that each child is theirs.
class AgreementRepository {
  final Dio _client;

  const AgreementRepository(this._client);

  static const _path = 'parents/agreements';

  /// The text and the language that the parent has on the screen.
  static Map<String, Object> get _text => {
    'textVersion': agreementTextVersion,
    'language': AppLanguage.current.code,
  };

  Future<MyAgreements> get() async {
    final response = await _client.get<Map<String, dynamic>>(_path);
    return MyAgreements.fromJson(response.data!);
  }

  /// One agreement for each of these new children.
  Future<void> agreeForNew(List<String> fullNames) => _agree([
    for (final name in fullNames) {'fullName': name, 'agrees': true},
  ]);

  Future<void> agreeFor(Agreement child) => _agree([
    {..._idOf(child), 'agrees': true},
  ]);

  Future<void> _agree(List<Map<String, Object?>> children) =>
      _client.post<void>(_path, data: {..._text, 'children': children});

  /// Without a [child], the school only learns that the parent refused.
  Future<void> refuse(Agreement? child) => _client.post<void>(
    '$_path/refuse',
    data: {..._text, if (child != null) ..._idOf(child)},
  );

  Future<void> withdraw(String id) => _client.post<void>('$_path/$id/withdraw');

  static Map<String, Object?> _idOf(Agreement child) => child.id == null
      ? {'studentId': child.studentId}
      : {'agreementId': child.id};
}
