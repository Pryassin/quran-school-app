import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../data/auth_repository.dart';
import '../providers/session_provider.dart';

/// Figma section "Login". The router leaves this screen after the login.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _isLoading = false;
  late String? _error = ref.read(sessionProvider.notifier).hasExpired
      ? t('Your session ended. Log in again.')
      : null;
  bool _isUsernameWrong = false;
  bool _isPasswordWrong = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Hides the error once the user corrects something.
  void _onChanged(String _) {
    if (_error != null) _showError(null);
  }

  void _showError(
    String? message, {
    bool username = false,
    bool password = false,
  }) => setState(() {
    _error = message;
    _isUsernameWrong = username;
    _isPasswordWrong = password;
  });

  Future<void> _login() async {
    if (_isLoading) return;
    final username = _username.text.trim();
    final password = _password.text;
    if (username.isEmpty) {
      _showError(t('Enter your username.'), username: true);
      _usernameFocus.requestFocus();
      return;
    }
    if (password.isEmpty) {
      _showError(t('Enter your password.'), password: true);
      _passwordFocus.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    _showError(null);
    setState(() => _isLoading = true);
    try {
      await ref.read(sessionProvider.notifier).login(username, password);
      // Lets the phone offer to save the password.
      TextInput.finishAutofillContext();
    } on LoginException catch (error) {
      if (!mounted) return;
      final isWrong = error.failure == LoginFailure.wrongCredentials;
      _showError(
        _messageOf(error.failure),
        username: isWrong,
        password: isWrong,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  static String _messageOf(LoginFailure failure) => switch (failure) {
    LoginFailure.wrongCredentials => t(
      'Wrong username or password. Try again.',
    ),
    LoginFailure.noConnection => t(
      "Can't connect. Check your internet and try again.",
    ),
    LoginFailure.tooManyTries => t(
      'Too many tries. Wait a moment and try again.',
    ),
    LoginFailure.blocked => t(
      'Too many wrong passwords. Wait 15 minutes and try again.',
    ),
    LoginFailure.noAgreement => t(
      'You can no longer log in. Ask your parents or your school.',
    ),
    LoginFailure.unknown => t('Something went wrong. Try again.'),
  };

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Behind the logo. In Figma the status bar is 44 high.
            Positioned(
              top: MediaQuery.paddingOf(context).top - 44,
              left: 0,
              right: 0,
              child: SvgPicture.asset(
                'assets/images/login_pattern.svg',
                colorFilter: AppColors.patternFilter,
                excludeFromSemantics: true,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 52, 16, 24),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _LoginHeader(),
                      const SizedBox(height: 32),
                      AppTextField(
                        label: t('Username'),
                        hint: t('Enter your username'),
                        icon: 'assets/icons/user.svg',
                        controller: _username,
                        focusNode: _usernameFocus,
                        enabled: !_isLoading,
                        hasError: _isUsernameWrong,
                        autofillHints: const [AutofillHints.username],
                        onChanged: _onChanged,
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: t('Password'),
                        hint: t('Enter your password'),
                        icon: 'assets/icons/lock.svg',
                        controller: _password,
                        focusNode: _passwordFocus,
                        enabled: !_isLoading,
                        hasError: _isPasswordWrong,
                        isPassword: true,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onChanged: _onChanged,
                        onSubmitted: (_) => _login(),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        _ErrorLine(message: error),
                      ],
                      // The button's touch area adds 4 px above and below.
                      const SizedBox(height: 20),
                      AppWideButton(
                        label: t('Log in'),
                        onPressed: _login,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t('Forgot your password? Ask your school.'),
                        textAlign: TextAlign.center,
                        style: AppTypography.loginNote,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SvgPicture.asset(
          'assets/images/school_logo.svg',
          width: 110,
          height: 110,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 26),
        Text.rich(
          TextSpan(
            text: t('Welcome to\n'),
            children: [
              TextSpan(
                text: t('The Companions School'),
                style: TextStyle(color: AppColors.primaryGreen),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: AppTypography.loginTitle,
        ),
        const SizedBox(height: 8),
        Text(
          t('Log in to follow your classes and homework'),
          textAlign: TextAlign.center,
          style: AppTypography.loginSubtitle,
        ),
      ],
    );
  }
}

class _ErrorLine extends StatelessWidget {
  final String message;

  const _ErrorLine({required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/icons/error_circle.svg',
            colorFilter: AppColors.errorIconFilter,
            width: 16,
            height: 16,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: AppTypography.loginNote.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
