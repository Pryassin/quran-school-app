import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Labeled text field with an icon. Figma: 56 high, radius 12.
class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final String? icon;

  /// More than one makes a taller field for a longer text.
  final int lines;

  /// The color of a card by default.
  final Color? color;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;
  final bool hasError;

  /// Hides the text and adds a button to show it.
  final bool isPassword;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;

  /// Longer text cannot be typed.
  final int? maxLength;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.icon,
    this.lines = 1,
    this.color,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.enabled = true,
    this.hasError = false,
    this.onSubmitted,
    this.autofillHints,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.maxLength,
    this.isPassword = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isHidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final border = widget.hasError ? AppColors.error : AppColors.heroCardBorder;
    final icon = widget.icon;
    final isLong = widget.lines > 1;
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
              autocorrect: isLong,
              enableSuggestions: isLong,
              minLines: widget.lines,
              maxLines: widget.lines,
              textCapitalization: isLong
                  ? TextCapitalization.sentences
                  : TextCapitalization.none,
              autofillHints: widget.autofillHints,
              keyboardType: widget.keyboardType,
              textInputAction: isLong
                  ? TextInputAction.newline
                  : widget.textInputAction,
              inputFormatters: [
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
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
                fillColor: widget.color ?? AppColors.assignmentCardBg,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: icon == null ? 16 : 0,
                  vertical: isLong ? 16 : 19,
                ),
                prefixIcon: icon == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: 16, right: 12),
                        child: SvgPicture.asset(
                          icon,
                          width: 24,
                          height: 24,
                          colorFilter: AppColors.iconFilter,
                        ),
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
    tooltip: _isHidden ? t('Show password') : t('Hide password'),
    icon: SvgPicture.asset(
      _isHidden ? 'assets/icons/eye.svg' : 'assets/icons/eye_off.svg',
      width: 24,
      height: 24,
      colorFilter: AppColors.iconFilter,
    ),
  );

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
}
