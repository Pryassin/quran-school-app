/// News of the school.
class NewsItem {
  final String id;
  final String title;
  final String content;

  /// The file to show above the news, if any.
  final String? imageId;

  const NewsItem({
    required this.id,
    required this.title,
    required this.content,
    this.imageId,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    imageId: json['imageId'] as String?,
  );
}
