import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'session_provider.dart';

/// A list that belongs to the logged in user. It is loaded again for each
/// login and without automatic retries, and is empty when nobody is logged in.
FutureProvider<List<T>> sessionListProvider<T>(
  Future<List<T>> Function(Ref ref) load,
) => FutureProvider<List<T>>(
  (ref) => _loadForSession(ref, () => load(ref)),
  retry: (_, _) => null,
);

/// Like [sessionListProvider], with one list for each id.
FutureProviderFamily<List<T>, String> sessionListProviderFamily<T>(
  Future<List<T>> Function(Ref ref, String id) load,
) => FutureProvider.family<List<T>, String>(
  (ref, id) => _loadForSession(ref, () => load(ref, id)),
  retry: (_, _) => null,
);

Future<List<T>> _loadForSession<T>(
  Ref ref,
  Future<List<T>> Function() load,
) async => ref.watch(sessionTokenProvider) == null ? const [] : await load();
