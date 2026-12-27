import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/student_profile_provider.dart';
import 'profile_row.dart';

/// Asks the school to delete the account, or takes that request back. The
/// dialogs are not in Figma.
class DeleteAccountRow extends ConsumerStatefulWidget {
  const DeleteAccountRow({super.key});

  @override
  ConsumerState<DeleteAccountRow> createState() => _DeleteAccountRowState();
}

class _DeleteAccountRowState extends ConsumerState<DeleteAccountRow> {
  bool _isSending = false;

  Future<void> _open({required bool isRequested}) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => isRequested
          ? const _ConfirmDialog(
              title: 'Deletion requested',
              message: 'Your school has not answered yet.',
              dismissLabel: 'Close',
              confirmLabel: 'Cancel request',
            )
          : const _ConfirmDialog(
              title: 'Delete your account?',
              message:
                  'Your school has to accept first. After that you cannot '
                  'log in or see your homework and grades anymore.',
              dismissLabel: 'Cancel',
              confirmLabel: 'Send request',
              confirmColor: AppColors.error,
            ),
    );
    if (isConfirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final profile = ref.read(studentProfileProvider.notifier);
    setState(() => _isSending = true);
    try {
      await (isRequested
          ? profile.cancelDeletion()
          : profile.requestDeletion());
    } on DioException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error.isConnectionProblem
                  ? "Can't connect. Check your internet and try again."
                  : 'Could not send your request. Try again.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(studentProfileProvider).value;
    final isRequested = profile?.isDeletionRequested ?? false;
    return ProfileRow(
      icon: 'trash',
      label: 'Delete Account',
      value: isRequested ? 'Requested' : null,
      onTap: profile == null || _isSending
          ? null
          : () => _open(isRequested: isRequested),
    );
  }
}

/// Returns true when confirmed.
class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String dismissLabel;
  final String confirmLabel;
  final Color confirmColor;

  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.dismissLabel,
    required this.confirmLabel,
    this.confirmColor = AppColors.primaryGreen,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      scrollable: true,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(dismissLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: confirmColor),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
