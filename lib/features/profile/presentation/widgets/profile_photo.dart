import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_messenger.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/app_user_avatar.dart';
import '../../providers/profile_provider.dart';

enum _PhotoAction { camera, gallery, remove }

/// The user's photo, or their initials. Tapping it changes the photo.
/// Figma: 120 px, with a 20 px camera badge.
class ProfilePhoto extends ConsumerStatefulWidget {
  final String name;

  const ProfilePhoto({super.key, required this.name});

  @override
  ConsumerState<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends ConsumerState<ProfilePhoto> {
  static const _size = 120.0;

  bool _isSaving = false;

  Future<void> _change({required bool hasPhoto}) async {
    final action = await showAppSheet<_PhotoAction>(
      context,
      _PhotoSheet(hasPhoto: hasPhoto),
    );
    if (action == null || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final profile = ref.read(profileProvider.notifier);
    try {
      if (action == _PhotoAction.remove) {
        setState(() => _isSaving = true);
        await profile.removePhoto();
      } else {
        final photo = await ref.read(profilePhotoPickerProvider)(
          action == _PhotoAction.camera
              ? ImageSource.camera
              : ImageSource.gallery,
        );
        if (photo == null || !mounted) return;
        setState(() => _isSaving = true);
        await profile.uploadPhoto(photo);
      }
    } on Exception catch (error) {
      messenger.showMessage(_messageOf(error));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String _messageOf(Exception error) => switch (error) {
    DioException(isConnectionProblem: true) => t(
      "Can't connect. Check your internet and try again.",
    ),
    DioException(code: 'File.TooLarge') => t(
      'This photo is too large. The limit is 10 MB.',
    ),
    DioException(code: 'File.InvalidType') => t(
      'Only JPG and PNG photos can be used.',
    ),
    DioException() => t('Could not change your photo. Try again.'),
    _ => t('Could not open the photo. Try again.'),
  };

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final photoId = profile?.photoId;
    final canChange = profile != null && !_isSaving;

    return Semantics(
      button: true,
      enabled: canChange,
      label: t('Change photo'),
      child: GestureDetector(
        onTap: canChange ? () => _change(hasPhoto: photoId != null) : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AppUserAvatar(
              name: widget.name,
              photoId: photoId,
              size: _size,
              isFaded: _isSaving,
            ),
            if (_isSaving) const AppSpinner(),
            const Positioned(right: 4, bottom: 9, child: _CameraBadge()),
          ],
        ),
      ),
    );
  }
}

class _CameraBadge extends StatelessWidget {
  const _CameraBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: AppColors.greenFill,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        'assets/icons/camera.svg',
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        excludeFromSemantics: true,
      ),
    );
  }
}

/// The ways to change the photo. Not in Figma.
class _PhotoSheet extends StatelessWidget {
  final bool hasPhoto;

  const _PhotoSheet({required this.hasPhoto});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (action, icon, label, color) in [
              (
                _PhotoAction.camera,
                'camera',
                t('Take a photo'),
                AppColors.assignmentText,
              ),
              (
                _PhotoAction.gallery,
                'image',
                t('Choose from gallery'),
                AppColors.assignmentText,
              ),
              if (hasPhoto)
                (
                  _PhotoAction.remove,
                  'trash',
                  t('Remove photo'),
                  AppColors.error,
                ),
            ])
              ListTile(
                leading: SvgPicture.asset(
                  'assets/icons/$icon.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  excludeFromSemantics: true,
                ),
                title: Text(
                  label,
                  style: AppTypography.field.copyWith(color: color),
                ),
                onTap: () => Navigator.pop(context, action),
              ),
          ],
        ),
      ),
    );
  }
}
