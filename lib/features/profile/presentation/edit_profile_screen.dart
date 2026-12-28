import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_error.dart';
import '../../../core/widgets/app_form_error.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/user_profile.dart';
import '../providers/profile_provider.dart';

/// Changes the user's email, phone and address. Not in Figma.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _StudentEditProfileScreenState();
}

class _StudentEditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // The edit button only shows once the profile is loaded.
  late final UserProfile _profile =
      ref.read(profileProvider).value ?? const UserProfile();
  late final _email = TextEditingController(text: _profile.email);
  late final _phone = TextEditingController(text: _profile.phoneNumber);
  late final _address = TextEditingController(text: _profile.address);

  bool _isSaving = false;
  bool _isEmailWrong = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _showError(String? message, {bool email = false}) => setState(() {
    _error = message;
    _isEmailWrong = email;
  });

  /// Hides the error once the user corrects something.
  void _onChanged(String _) {
    if (_error != null) _showError(null);
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final email = _email.text.trim();
    if (email.isNotEmpty && !_emailPattern.hasMatch(email)) {
      _showError(t('Enter a valid email, or leave it empty.'), email: true);
      return;
    }

    FocusScope.of(context).unfocus();
    _showError(null);
    setState(() => _isSaving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .updateContact(
            email: email,
            phoneNumber: _phone.text.trim(),
            address: _address.text.trim(),
          );
      if (mounted) context.pop();
    } on DioException catch (error) {
      if (!mounted) return;
      _showError(
        error.isConnectionProblem
            ? t("Can't connect. Check your internet and try again.")
            : t('Could not save your information. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: t('Personal information'),
              onBack: () => context.pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    AppTextField(
                      label: t('Email'),
                      hint: t('Enter your email'),
                      icon: 'assets/icons/email.svg',
                      controller: _email,
                      enabled: !_isSaving,
                      hasError: _isEmailWrong,
                      maxLength: 254,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      onChanged: _onChanged,
                    ),
                    AppTextField(
                      label: t('Phone'),
                      hint: t('Enter your phone number'),
                      icon: 'assets/icons/phone.svg',
                      controller: _phone,
                      enabled: !_isSaving,
                      maxLength: 30,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      onChanged: _onChanged,
                    ),
                    AppTextField(
                      label: t('Address'),
                      hint: t('Enter your address'),
                      icon: 'assets/icons/home.svg',
                      controller: _address,
                      enabled: !_isSaving,
                      maxLength: 200,
                      keyboardType: TextInputType.streetAddress,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                      textInputAction: TextInputAction.done,
                      onChanged: _onChanged,
                      onSubmitted: (_) => _save(),
                    ),
                    AppFormError(_error),
                    AppWideButton(
                      label: t('Save'),
                      onPressed: _save,
                      isLoading: _isSaving,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
