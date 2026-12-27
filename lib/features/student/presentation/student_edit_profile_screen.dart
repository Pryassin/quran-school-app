import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/models/user_profile.dart';
import '../providers/student_profile_provider.dart';

/// Changes the student's email, phone and address. Not in Figma.
class StudentEditProfileScreen extends ConsumerStatefulWidget {
  const StudentEditProfileScreen({super.key});

  @override
  ConsumerState<StudentEditProfileScreen> createState() =>
      _StudentEditProfileScreenState();
}

class _StudentEditProfileScreenState
    extends ConsumerState<StudentEditProfileScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // The edit button only shows once the profile is loaded.
  late final UserProfile _profile =
      ref.read(studentProfileProvider).value ?? const UserProfile();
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

  /// Hides the error once the student corrects something.
  void _onChanged(String _) {
    if (_error != null) _showError(null);
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final email = _email.text.trim();
    if (email.isNotEmpty && !_emailPattern.hasMatch(email)) {
      _showError('Enter a valid email, or leave it empty.', email: true);
      return;
    }

    FocusScope.of(context).unfocus();
    _showError(null);
    setState(() => _isSaving = true);
    try {
      await ref
          .read(studentProfileProvider.notifier)
          .updateContact(
            email: email,
            phoneNumber: _phone.text.trim(),
            address: _address.text.trim(),
          );
      if (mounted) context.go('/student/profile');
    } on DioException catch (error) {
      if (!mounted) return;
      _showError(
        error.isConnectionProblem
            ? "Can't connect. Check your internet and try again."
            : 'Could not save your information. Try again.',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: 'Personal information',
              onBack: () => context.go('/student/profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    AppTextField(
                      label: 'Email',
                      hint: 'Enter your email',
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
                      label: 'Phone',
                      hint: 'Enter your phone number',
                      icon: 'assets/icons/phone.svg',
                      controller: _phone,
                      enabled: !_isSaving,
                      maxLength: 30,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      onChanged: _onChanged,
                    ),
                    AppTextField(
                      label: 'Address',
                      hint: 'Enter your address',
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
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: AppTypography.loginNote.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    AppWideButton(
                      label: 'Save',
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
