import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Labeled text field with an icon. Figma: 56 high, radius 12.
class LoginField extends StatefulWidget {
  final String label;
  final String hint;
  final String icon;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool hasError;

  /// Hides the text and adds a button to show it.
  final bool isPassword;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const LoginField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hasError,
    required this.onChanged,
    required this.onSubmitted,
    this.isPassword = false,
  });

  @override
  State<LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<LoginField> {
  late bool _isHidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final border = widget.hasError ? AppColors.error : AppColors.heroCardBorder;
    return Opacity(
      opacity: widget.enabled ? 1 : 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The field itself carries the label for screen readers.
          ExcludeSemantics(
            child: Text(widget.label, style: AppTypography.field),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              enabled: widget.enabled,
              obscureText: _isHidden,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: [
                widget.isPassword
                    ? AutofillHints.password
                    : AutofillHints.username,
              ],
              textInputAction: widget.isPassword
                  ? TextInputAction.done
                  : TextInputAction.next,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: AppTypography.field,
              cursorColor: AppColors.primaryGreen,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: AppTypography.field.copyWith(
                  color: AppColors.fieldHint,
                ),
                filled: true,
                fillColor: AppColors.assignmentCardBg,
                contentPadding: const EdgeInsets.symmetric(vertical: 19),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 12),
                  child: SvgPicture.asset(widget.icon, width: 24, height: 24),
                ),
                prefixIconConstraints: const BoxConstraints(minHeight: 24),
                suffixIcon: widget.isPassword ? _buildVisibilityButton() : null,
                enabledBorder: _border(border),
                disabledBorder: _border(border),
                focusedBorder: _border(
                  widget.hasError ? AppColors.error : AppColors.primaryGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisibilityButton() => IconButton(
    onPressed: () => setState(() => _isHidden = !_isHidden),
    tooltip: _isHidden ? 'Show password' : 'Hide password',
    icon: SvgPicture.asset(
      _isHidden ? 'assets/icons/eye.svg' : 'assets/icons/eye_off.svg',
      width: 24,
      height: 24,
    ),
  );

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
}
