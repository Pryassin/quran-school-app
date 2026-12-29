import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import 'api_client.dart';

/// Sends files to the backend and downloads them again.
class FileRepository {
  /// Limit of the backend.
  static const maxFileSize = 10 * 1024 * 1024;

  final Dio _client;

  const FileRepository(this._client);

  /// Returns the id of the uploaded file. [name] replaces the file's own name.
  Future<String> upload(XFile file, {String? name}) async {
    final response = await _client.post<Map<String, dynamic>>(
      'files/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: name ?? file.name,
        ),
      }),
    );
    return response.data!['id'] as String;
  }

  Future<Uint8List> download(String id) async {
    final response = await _client.get<List<int>>(
      'files/$id',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }
}

final fileRepositoryProvider = Provider(
  (ref) => FileRepository(ref.watch(apiClientProvider)),
);

/// The content of a file by its id. It is dropped from memory when no screen
/// shows it.
final fileProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, id) => ref.watch(fileRepositoryProvider).download(id),
  retry: (_, _) => null,
);

/// An image file by its id. Null until it is loaded, or when loading failed.
final fileImageProvider = Provider.autoDispose.family<ImageProvider?, String>((
  ref,
  id,
) {
  final bytes = ref.watch(fileProvider(id)).value;
  return bytes == null ? null : MemoryImage(bytes);
});
