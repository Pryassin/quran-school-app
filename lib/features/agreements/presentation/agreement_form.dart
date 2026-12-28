import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_button_page.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_form_error.dart';
import '../../../core/widgets/app_messenger.dart';
import '../../../core/widgets/app_outline_button.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_text_link.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../data/agreement.dart';
import '../providers/agreement_provider.dart';
import 'agreement_errors.dart';
import 'widgets/agreement_result.dart';
import 'widgets/agreement_text_card.dart';

/// As many as the backend saves at once.
const _maxChildren = 10;

/// A child in the form. The box is never ticked in advance.
class _Entry {
  final name = TextEditingController();
  final focus = FocusNode();
  bool agrees = false;

  void dispose() {
    name.dispose();
    focus.dispose();
  }
}

/// Explains what the school keeps and asks the parent to agree, from the
/// Figma section "Parent consent".
class AgreementForm extends ConsumerStatefulWidget {
  /// A child the school knows already. Without it, the parent types the names.
  final Agreement? child;

  /// Null when the parent has to answer first.
  final VoidCallback? onBack;

  /// Called when the parent leaves the page after agreeing.
  final VoidCallback? onAgreed;

  /// Adds the choice to refuse.
  final VoidCallback? onRefused;

  const AgreementForm({
    super.key,
    this.child,
    this.onBack,
    this.onAgreed,
    this.onRefused,
  });

  @override
  ConsumerState<AgreementForm> createState() => _AgreementFormState();
}

class _AgreementFormState extends ConsumerState<AgreementForm> {
  final _entries = [_Entry()];
  bool _isSending = false;
  String? _error;

  /// The names, once they are saved.
  List<String>? _saved;
  DateTime? _savedAt;

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.dispose();
    }
    super.dispose();
  }

  bool get _isComplete => _entries.every(
    (entry) =>
        entry.agrees &&
        (widget.child != null || entry.name.text.trim().isNotEmpty),
  );

  /// Sends [action]. False when it failed, and then the page says why.
  Future<bool> _send(Future<void> Function() action) async {
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await action();
      return true;
    } on DioException catch (error) {
      if (mounted) setState(() => _error = describeAgreementError(error));
      return false;
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _agree() async {
    FocusScope.of(context).unfocus();
    final child = widget.child;
    final names = child == null
        ? [for (final entry in _entries) entry.name.text.trim()]
        : [child.childName];
    final repository = ref.read(agreementRepositoryProvider);
    final isSaved = await _send(
      () => child == null
          ? repository.agreeForNew(names)
          : repository.agreeFor(child),
    );
    if (!isSaved || !mounted) return;
    setState(() {
      _saved = names;
      _savedAt = DateTime.now();
    });
  }

  Future<void> _refuse() async {
    final child = widget.child;
    final isConfirmed = await showConfirmDialog(
      context,
      title: t('You do not agree?'),
      message: child != null && child.hasAccount
          ? t(
              '{name} will no longer be able to log in, and the school will be '
              'told. You can agree again later.',
              {'name': child.firstName},
            )
          : t(
              'Then the school cannot open an account for your child. You can '
              'come back and agree later.',
            ),
      confirmLabel: t('I do not agree'),
      cancelLabel: t('Go back'),
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;
    final isSaved = await _send(() async {
      await ref.read(agreementRepositoryProvider).refuse(child);
      ref.invalidate(myAgreementsProvider);
      await ref.read(myAgreementsProvider.future);
    });
    if (isSaved && mounted) widget.onRefused?.call();
  }

  /// Leaves the page once the new agreements are loaded.
  Future<void> _leave({required bool forAnotherChild}) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final isLoaded = await _send(
      () => ref.refresh(myAgreementsProvider.future),
    );
    if (!isLoaded) {
      if (_error case final error?) messenger.showMessage(error);
      return;
    }
    if (forAnotherChild) {
      router.go('/parent/profile/agreements/new');
      if (mounted) _restart();
    } else {
      widget.onAgreed?.call();
    }
  }

  /// Empties the form, when it is still on the screen for another child.
  void _restart() => setState(() {
    for (final entry in _entries) {
      entry.dispose();
    }
    _entries
      ..clear()
      ..add(_Entry());
    _saved = null;
  });

  void _addChild() {
    final entry = _Entry();
    setState(() => _entries.add(entry));
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => mounted ? entry.focus.requestFocus() : null,
    );
  }

  void _removeChild(_Entry entry) {
    setState(() => _entries.remove(entry));
    // Its field is still on the screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => entry.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final saved = _saved;
    if (saved != null) return _buildThanks(saved);

    final child = widget.child;
    final onBack = widget.onBack;
    final isNewText = child != null && child.isAgreed && child.mustAnswer;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (onBack != null)
              AppScreenHeader(title: t('Your agreement'), onBack: onBack)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Text(
                  t('Your agreement'),
                  textAlign: TextAlign.center,
                  style: AppTypography.screenTitle,
                ),
              ),
            Expanded(
              child: AppButtonPage(
                button: AppWideButton(
                  label: t('Confirm'),
                  isLoading: _isSending,
                  onPressed: _isComplete ? _agree : null,
                ),
                footer: widget.onRefused == null
                    ? null
                    : AppTextLink(
                        label: t('I do not agree'),
                        onTap: _isSending ? () {} : _refuse,
                      ),
                children: [
                  Text(
                    child == null
                        ? t('Before we open an account for your child')
                        : t('Do you agree for {name}?', {
                            'name': child.firstName,
                          }),
                    style: AppTypography.heading,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isNewText
                        ? t(
                            'This text has changed since you agreed. Please '
                            'read it again.',
                          )
                        : t(
                            'Please read this page. You decide for your child, '
                            'and you can change your mind later.',
                          ),
                    style: AppTypography.listBody,
                  ),
                  const SizedBox(height: 16),
                  const AgreementTextCard(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppTextLink(
                      label: t('Read the full privacy policy'),
                      onTap: () => context.push('/parent/privacy'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (child != null)
                    _AgreeBox(
                      text: _agreeText(child.firstName),
                      value: _entries.single.agrees,
                      onChanged: _isSending
                          ? null
                          : (value) => _tick(_entries.single, value),
                    )
                  else ...[
                    for (final (index, entry) in _entries.indexed) ...[
                      if (index > 0) const SizedBox(height: 16),
                      _buildEntry(index, entry),
                    ],
                    if (_entries.length < _maxChildren) ...[
                      const SizedBox(height: 12),
                      AppOutlineButton(
                        icon: Icons.add,
                        label: t('Add another child'),
                        onPressed: _isSending ? null : _addChild,
                      ),
                    ],
                  ],
                  AppFormError(_error),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _tick(_Entry entry, bool value) => setState(() => entry.agrees = value);

  static String _agreeText(String? name) => name == null || name.isEmpty
      ? t(
          'I agree that the school keeps and uses this information about my '
          'child, as explained above.',
        )
      : t(
          'I agree that the school keeps and uses this information about '
          '{name}, as explained above.',
          {'name': name},
        );

  Widget _buildEntry(int index, _Entry entry) {
    final isOnly = _entries.length == 1;
    return Column(
      key: ObjectKey(entry),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: isOnly
              ? t('Your child’s full name')
              : t('Child {number}: full name', {'number': index + 1}),
          hint: t('First and last name'),
          icon: 'assets/icons/user.svg',
          controller: entry.name,
          focusNode: entry.focus,
          enabled: !_isSending,
          maxLength: 100,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 8),
        _AgreeBox(
          text: _agreeText(
            isOnly ? null : Agreement.firstNameOf(entry.name.text),
          ),
          value: entry.agrees,
          onChanged: _isSending ? null : (value) => _tick(entry, value),
        ),
        if (index > 0)
          Align(
            alignment: Alignment.centerRight,
            child: AppTextLink(
              label: t('Remove this child'),
              onTap: () => _removeChild(entry),
            ),
          ),
      ],
    );
  }

  Widget _buildThanks(List<String> names) {
    final date = formatLongDate(_savedAt!);
    final child = widget.child;
    final isOne = names.length == 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(forAnotherChild: false);
      },
      child: AgreementResult(
        isAgreed: true,
        title: t('Thank you'),
        messages: [
          if (isOne)
            t('Your agreement for {name} was saved on {date}.', {
              'name': names.single,
              'date': date,
            })
          else
            t('Your agreements for {names} and {last} were saved on {date}.', {
              'names': names.take(names.length - 1).join(', '),
              'last': names.last,
              'date': date,
            }),
          if (child != null && child.hasAccount)
            t('You can find your agreement in your profile.')
          else if (isOne)
            t(
              'The school can now open the account. You can find your '
              'agreement in your profile.',
            )
          else
            t(
              'The school can now open the {count} accounts. You can find each '
              'agreement in your profile.',
              {'count': names.length},
            ),
        ],
        button: AppWideButton(
          label: t('Continue'),
          isLoading: _isSending,
          onPressed: () => _leave(forAnotherChild: false),
        ),
        link: child != null || _isSending
            ? null
            : AppTextLink(
                label: t('Agree for another child'),
                onTap: () => _leave(forAnotherChild: true),
              ),
      ),
    );
  }
}

/// The box that the parent ticks, with the whole sentence as touch area.
class _AgreeBox extends StatelessWidget {
  final String text;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _AgreeBox({
    required this.text,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      // Its own surface, for the ripple of a tap.
      child: Material(
        type: MaterialType.transparency,
        child: CheckboxListTile(
          value: value,
          onChanged: onChanged == null ? null : (value) => onChanged!(value!),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
          horizontalTitleGap: 4,
          activeColor: AppColors.greenFill,
          checkColor: Colors.white,
          side: BorderSide(color: AppColors.textMuted, width: 1.5),
          title: Text(text, style: AppTypography.listBody),
        ),
      ),
    );
  }
}
