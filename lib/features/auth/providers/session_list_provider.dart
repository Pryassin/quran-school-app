import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_provider.dart';

/// A list that belongs to the logged in user. It is loaded again for each
/// login and without automatic retries, and is empty when nobody is logged in.
FutureProvider<List<T>> sessionListProvider<T>(
  Future<List<T>> Function(Ref ref) load,
) => FutureProvider<List<T>>((ref) async {
  if (ref.watch(sessionTokenProvider) == null) return const [];
  return load(ref);
}, retry: (_, _) => null);
