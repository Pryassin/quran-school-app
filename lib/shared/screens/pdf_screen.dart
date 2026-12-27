import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/network/file_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_async_screen.dart';
import '../../core/widgets/skeleton_bone.dart';

/// A PDF of a homework. Not in Figma.
class PdfScreen extends ConsumerWidget {
  final String fileId;

  const PdfScreen({super.key, required this.fileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(fileProvider(fileId)),
      title: 'PDF',
      onBack: () => context.pop(),
      skeleton: const SkeletonPage(
        label: 'Loading the PDF',
        children: [
          SkeletonHeader(),
          SizedBox(height: 24),
          SkeletonBone(width: double.infinity, height: 480),
        ],
      ),
      errorMessage: 'This PDF could not be loaded',
      onRetry: () => ref.invalidate(fileProvider(fileId)),
      builder: (bytes) => PdfViewer.data(
        bytes,
        sourceName: fileId,
        params: PdfViewerParams(
          backgroundColor: AppColors.skeletonLight,
          errorBannerBuilder: (_, _, _, _) => const Center(
            child: Text(
              'This PDF could not be opened',
              style: AppTypography.stateMessage,
            ),
          ),
        ),
      ),
    );
  }
}
