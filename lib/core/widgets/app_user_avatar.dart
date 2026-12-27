import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/file_repository.dart';
import 'app_initials_avatar.dart';

/// The photo of a user by its file id. Shows their initials while it loads,
/// and when they have no photo.
class AppUserAvatar extends ConsumerWidget {
  final String name;
  final String? photoId;
  final double size;

  /// Covers the avatar with gray.
  final bool isFaded;

  const AppUserAvatar({
    super.key,
    required this.name,
    required this.photoId,
    required this.size,
    this.isFaded = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoId = this.photoId;
    return AppInitialsAvatar(
      name: name,
      size: size,
      photo: photoId == null ? null : ref.watch(fileImageProvider(photoId)),
      isFaded: isFaded,
    );
  }
}
