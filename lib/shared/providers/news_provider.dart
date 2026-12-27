import '../../core/network/api_client.dart';
import '../../features/auth/providers/session_list_provider.dart';
import '../models/news_item.dart';

/// The news of the school, the newest first.
final newsProvider = sessionListProvider<NewsItem>(
  (ref) => ref.watch(apiClientProvider).getList('news', NewsItem.fromJson),
);
