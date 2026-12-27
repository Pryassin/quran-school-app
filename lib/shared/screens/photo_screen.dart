import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/file_repository.dart';
import '../../core/widgets/app_async_screen.dart';
import '../../core/widgets/skeleton_bone.dart';

/// A photo of a homework, which can be zoomed. Not in Figma.
class PhotoScreen extends ConsumerWidget {
  final String fileId;

  const PhotoScreen({super.key, required this.fileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(fileProvider(fileId)),
      title: 'Photo',
      onBack: () => context.pop(),
      skeleton: const SkeletonPage(
        label: 'Loading the photo',
        children: [
          SkeletonHeader(),
          SizedBox(height: 24),
          SkeletonBone(width: double.infinity, height: 480),
        ],
      ),
      errorMessage: 'This photo could not be loaded',
      onRetry: () => ref.invalidate(fileProvider(fileId)),
      builder: (bytes) => InteractiveViewer(
        maxScale: 5,
        child: SizedBox.expand(
          child: Image.memory(
            bytes,
            fit: BoxFit.contain,
            semanticLabel: 'Homework photo',
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
