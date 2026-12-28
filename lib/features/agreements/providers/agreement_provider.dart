import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/providers/session_provider.dart';
import '../data/agreement.dart';
import '../data/agreement_repository.dart';

final agreementRepositoryProvider = Provider(
  (ref) => AgreementRepository(ref.watch(apiClientProvider)),
);

/// What the logged in parent decided. Loaded again for each login.
final myAgreementsProvider = FutureProvider<MyAgreements>((ref) async {
  if (ref.watch(loginIdProvider) == null) {
    return const MyAgreements(
      hasAnswered: true,
      hasRefused: false,
      children: [],
    );
  }
  return ref.watch(agreementRepositoryProvider).get();
}, retry: (_, _) => null);
