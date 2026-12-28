import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_messenger.dart';
import '../../../../shared/models/user_session.dart';
import '../../../auth/providers/session_provider.dart';
import '../../providers/profile_provider.dart';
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
    final role = ref.read(sessionProvider).value?.role;
    final lost = role == UserSession.parentRole
        ? 'follow your children'
        : 'see your classes and homework';
    final isConfirmed = isRequested
        ? await showConfirmDialog(
            context,
            title: 'Deletion requested',
            message: 'Your school has not answered yet.',
            confirmLabel: 'Cancel request',
            cancelLabel: 'Close',
          )
        : await showConfirmDialog(
            context,
            title: 'Delete your account?',
            message:
                'Your school has to accept first. After that you cannot log '
                'in or $lost anymore.',
            confirmLabel: 'Send request',
            isDestructive: true,
          );
    if (!isConfirmed || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final profile = ref.read(profileProvider.notifier);
    setState(() => _isSending = true);
    try {
      await (isRequested
          ? profile.cancelDeletion()
          : profile.requestDeletion());
    } on DioException catch (error) {
      messenger.showMessage(
        error.isConnectionProblem
            ? "Can't connect. Check your internet and try again."
            : 'Could not send your request. Try again.',
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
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
