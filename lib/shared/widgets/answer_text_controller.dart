import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/homework_draft.dart';

/// Text field controller that keeps a style for every character.
class AnswerTextController extends TextEditingController {
  static const _bullet = '• ';

  List<AnswerStyle> _styles;

  /// Style of the text typed next.
  AnswerStyle _typingStyle = const AnswerStyle();

  AnswerTextController(WrittenAnswer answer)
    : _styles = [...answer.styles],
      super(text: answer.text);

  List<AnswerStyle> get styles => List.unmodifiable(_styles);

  /// Style of the selected text, or of the text typed next.
  AnswerStyle get currentStyle {
    final range = selection;
    return range.isValid && !range.isCollapsed
        ? _styles[range.start]
        : _typingStyle;
  }

  @override
  set value(TextEditingValue newValue) {
    if (newValue.text != text) {
      _updateStyles(newValue);
    } else if (newValue.selection != selection) {
      final caret = newValue.selection.baseOffset;
      if (caret > 0 && newValue.selection.isCollapsed) {
        _typingStyle = _styles[caret - 1];
      }
    }
    super.value = newValue;
  }

  /// Keeps the styles around an edit and gives new text the typing style.
  void _updateStyles(TextEditingValue newValue) {
    final before = text;
    final after = newValue.text;
    final shorter = before.length < after.length ? before.length : after.length;

    // New text ends at the caret, which settles where "a" went in "aaa".
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : after.length;
    var suffix = 0;
    while (suffix < shorter &&
        suffix < after.length - caret &&
        before[before.length - 1 - suffix] ==
            after[after.length - 1 - suffix]) {
      suffix++;
    }
    var prefix = 0;
    while (prefix < shorter - suffix && before[prefix] == after[prefix]) {
      prefix++;
    }
    // Replacing a selection replaces all of it, even characters that stay equal.
    final replaced = selection;
    if (replaced.isValid &&
        !replaced.isCollapsed &&
        prefix + suffix > before.length - (replaced.end - replaced.start) &&
        after.startsWith(before.substring(0, replaced.start)) &&
        after
            .substring(replaced.start)
            .endsWith(before.substring(replaced.end))) {
      prefix = replaced.start;
      suffix = before.length - replaced.end;
    }
    _styles = [
      ..._styles.take(prefix),
      ...List.filled(after.length - prefix - suffix, _typingStyle),
      ..._styles.skip(before.length - suffix),
    ];
  }

  /// Changes the selected text, or the text typed next.
  void applyStyle(AnswerStyle Function(AnswerStyle style) change) {
    final range = selection;
    if (range.isValid && !range.isCollapsed) {
      for (var i = range.start; i < range.end; i++) {
        _styles[i] = change(_styles[i]);
      }
    }
    _typingStyle = change(_typingStyle);
    notifyListeners();
  }

  /// Adds a bullet to the selected lines, or removes it if all have one.
  void toggleBullets() {
    final range = selection.isValid
        ? selection
        : TextSelection.collapsed(offset: text.length);
    final starts = <int>[
      range.start == 0 ? 0 : text.lastIndexOf('\n', range.start - 1) + 1,
    ];
    // A selection that ends at the start of a line does not include that line.
    for (var i = range.start; i < range.end - 1; i++) {
      if (text[i] == '\n') starts.add(i + 1);
    }
    final remove = starts.every((start) => text.startsWith(_bullet, start));

    var newText = text;
    final newStyles = [..._styles];
    var base = range.baseOffset;
    var extent = range.extentOffset;
    // From the last line up, so earlier positions stay correct.
    for (final start in starts.reversed) {
      if (remove) {
        final end = start + _bullet.length;
        newText = newText.replaceRange(start, end, '');
        newStyles.removeRange(start, end);
        base = _afterRemoval(base, start);
        extent = _afterRemoval(extent, start);
      } else if (!newText.startsWith(_bullet, start)) {
        newText = newText.replaceRange(start, start, _bullet);
        newStyles.insertAll(
          start,
          List.filled(_bullet.length, const AnswerStyle()),
        );
        if (base >= start) base += _bullet.length;
        if (extent >= start) extent += _bullet.length;
      }
    }
    _styles = newStyles;
    super.value = TextEditingValue(
      text: newText,
      selection: TextSelection(baseOffset: base, extentOffset: extent),
    );
  }

  static int _afterRemoval(int offset, int start) {
    if (offset <= start) return offset;
    final moved = offset - _bullet.length;
    return moved < start ? start : moved;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => TextSpan(style: style, children: buildAnswerSpans(text, _styles));
}

/// Formatted text, for the editor and for homework that was sent. [styles]
/// has one style per UTF-16 code unit of [text].
List<TextSpan> buildAnswerSpans(String text, List<AnswerStyle> styles) {
  final spans = <TextSpan>[];
  for (var start = 0; start < text.length;) {
    var end = start + 1;
    while (end < text.length && styles[end] == styles[start]) {
      end++;
    }
    spans.add(
      TextSpan(
        text: text.substring(start, end),
        style: _toTextStyle(styles[start]),
      ),
    );
    start = end;
  }
  return spans;
}

TextStyle _toTextStyle(AnswerStyle style) => TextStyle(
  fontWeight: style.bold ? FontWeight.w700 : null,
  fontStyle: style.italic ? FontStyle.italic : null,
  color: switch (style.color) {
    null => null,
    final color => AppColors.readable(color),
  },
  decoration: TextDecoration.combine([
    if (style.underline) TextDecoration.underline,
    if (style.strike) TextDecoration.lineThrough,
  ]),
);
