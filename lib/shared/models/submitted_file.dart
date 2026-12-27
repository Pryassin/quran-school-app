/// A file that the backend has.
class SubmittedFile {
  final String id;
  final String name;
  final String contentType;
  final int sizeInBytes;

  const SubmittedFile({
    required this.id,
    required this.name,
    required this.contentType,
    required this.sizeInBytes,
  });

  factory SubmittedFile.fromJson(Map<String, dynamic> json) => SubmittedFile(
    id: json['id'] as String,
    name: json['fileName'] as String,
    contentType: json['contentType'] as String,
    sizeInBytes: json['sizeInBytes'] as int,
  );

  bool get isImage => contentType.startsWith('image/');

  static List<SubmittedFile> listFromJson(Object? json) => [
    for (final file in json as List<dynamic>? ?? const [])
      SubmittedFile.fromJson(file as Map<String, dynamic>),
  ];
}
