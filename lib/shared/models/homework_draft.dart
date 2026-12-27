import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart' show XFile;

/// Formatting of one character of a written answer.
class AnswerStyle {
  final bool bold;
  final bool italic;
  final bool underline;
  final bool strike;

  /// Null means the normal text color.
  final Color? color;

  const AnswerStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.color,
  });

  AnswerStyle copyWith({
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
  }) => AnswerStyle(
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strike: strike ?? this.strike,
    color: color,
  );

  AnswerStyle withColor(Color? color) => AnswerStyle(
    bold: bold,
    italic: italic,
    underline: underline,
    strike: strike,
    color: color,
  );

  @override
  bool operator ==(Object other) =>
      other is AnswerStyle &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.strike == strike &&
      other.color == color;

  @override
  int get hashCode => Object.hash(bold, italic, underline, strike, color);
}

/// The text part of a homework, written in the text editor.
class WrittenAnswer {
  final String title;
  final String text;

  /// One style per UTF-16 code unit of [text].
  final List<AnswerStyle> styles;
  final TextAlign align;

  const WrittenAnswer({
    this.title = '',
    this.text = '',
    this.styles = const [],
    this.align = TextAlign.justify,
  });

  bool get isEmpty => title.trim().isEmpty && text.trim().isEmpty;
}

/// A PDF chosen from the phone.
class HomeworkPdf {
  final String name;
  final int sizeInBytes;
  final XFile file;

  const HomeworkPdf({
    required this.name,
    required this.sizeInBytes,
    required this.file,
  });
}

/// Homework that is being prepared and has not been sent yet.
class HomeworkDraft {
  final WrittenAnswer answer;
  final List<XFile> photos;
  final HomeworkPdf? pdf;

  const HomeworkDraft({
    this.answer = const WrittenAnswer(),
    this.photos = const [],
    this.pdf,
  });

  bool get isEmpty => answer.isEmpty && photos.isEmpty && pdf == null;
}
