import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_tappable.dart';
import '../../../../shared/widgets/answer_text_controller.dart';

/// Formatting bar of the text editor. Figma: a 234 x 32 pill with icons every
/// 24 px. The color square swaps the icons for a row of colors.
class AnswerToolbar extends StatefulWidget {
  final AnswerTextController controller;
  final TextAlign align;
  final ValueChanged<TextAlign> onAlignChanged;

  const AnswerToolbar({
    super.key,
    required this.controller,
    required this.align,
    required this.onAlignChanged,
  });

  @override
  State<AnswerToolbar> createState() => _AnswerToolbarState();
}

class _AnswerToolbarState extends State<AnswerToolbar> {
  static const _colors = <String, Color?>{
    'Black': null,
    'Green': AppColors.primaryGreen,
    'Red': Color(0xFFC62828),
    'Blue': Color(0xFF1565C0),
    'Orange': Color(0xFFB45309),
  };

  bool _showColors = false;

  @override
  Widget build(BuildContext context) {
    // Counts as part of the text field, so tapping it keeps the keyboard.
    return TextFieldTapRegion(
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => SizedBox(
          width: 234,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.selectedBg,
                  borderRadius: BorderRadius.circular(60),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 10),
                child: Row(
                  children: _showColors ? _colorButtons() : _formatButtons(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _formatButtons() {
    final controller = widget.controller;
    final style = controller.currentStyle;
    return [
      _button(
        'Italic',
        _svg('format_italic', style.italic),
        () => controller.applyStyle((s) => s.copyWith(italic: !style.italic)),
        isSelected: style.italic,
      ),
      _button(
        'Bold',
        _png('format_bold', style.bold),
        () => controller.applyStyle((s) => s.copyWith(bold: !style.bold)),
        isSelected: style.bold,
      ),
      _button(
        'Underline',
        _png('format_underline', style.underline),
        () => controller.applyStyle(
          (s) => s.copyWith(underline: !style.underline),
        ),
        isSelected: style.underline,
      ),
      _button(
        'Strikethrough',
        _png('format_strike', style.strike),
        () => controller.applyStyle((s) => s.copyWith(strike: !style.strike)),
        isSelected: style.strike,
      ),
      _button(
        'Text color',
        _swatch(style.color),
        () => setState(() => _showColors = true),
      ),
      _alignButton('Align left', 'format_align_left', TextAlign.left),
      _alignButton('Align center', 'format_align_center', TextAlign.center),
      _alignButton('Align right', 'format_align_right', TextAlign.right),
      _button(
        'Bullet list',
        _svg('format_list', false),
        controller.toggleBullets,
      ),
    ];
  }

  List<Widget> _colorButtons() => [
    for (final MapEntry(key: name, value: color) in _colors.entries)
      _button(name, _swatch(color), () {
        widget.controller.applyStyle((s) => s.withColor(color));
        setState(() => _showColors = false);
      }, isSelected: widget.controller.currentStyle.color == color),
  ];

  Widget _alignButton(String label, String icon, TextAlign align) {
    final isSelected = widget.align == align;
    return _button(
      label,
      _svg(icon, isSelected),
      // Tapping the active one returns to the justified text of the design.
      () => widget.onAlignChanged(isSelected ? TextAlign.justify : align),
      isSelected: isSelected,
    );
  }

  Widget _button(
    String label,
    Widget icon,
    VoidCallback onTap, {
    bool isSelected = false,
  }) {
    return Expanded(
      child: Semantics(
        label: label,
        selected: isSelected,
        child: AppTappable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(height: 48, child: Center(child: icon)),
        ),
      ),
    );
  }

  static Color _iconColor(bool isSelected) =>
      isSelected ? AppColors.primaryGreen : Colors.black;

  static Widget _svg(String name, bool isSelected) => SvgPicture.asset(
    'assets/icons/$name.svg',
    width: 24,
    height: 24,
    colorFilter: ColorFilter.mode(_iconColor(isSelected), BlendMode.srcIn),
  );

  static Widget _png(String name, bool isSelected) => Image.asset(
    'assets/icons/$name.png',
    width: 24,
    height: 24,
    color: _iconColor(isSelected),
  );

  static Widget _swatch(Color? color) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: color ?? Colors.black,
      borderRadius: BorderRadius.circular(1),
      border: Border.all(color: Colors.white),
    ),
  );
}
