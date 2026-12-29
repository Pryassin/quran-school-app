import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../core/l10n/app_language.dart';
import 'submitted_file.dart';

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

  factory AnswerStyle.fromJson(Map<String, dynamic> json) {
    final color = json['color'];
    final rgb = color is String
        ? int.tryParse(color.replaceFirst('#', ''), radix: 16)
        : null;
    return AnswerStyle(
      bold: json['bold'] == true,
      italic: json['italic'] == true,
      underline: json['underline'] == true,
      strike: json['strike'] == true,
      color: rgb == null ? null : Color(0xFF000000 | rgb),
    );
  }

  Map<String, Object> toJson() => {
    if (bold) 'bold': true,
    if (italic) 'italic': true,
    if (underline) 'underline': true,
    if (strike) 'strike': true,
    if (color case final color?)
      'color':
          '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
  };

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

/// The text of a homework or of its instructions, written in the text editor.
class WrittenAnswer {
  /// Limits of the backend.
  static const maxTitleLength = 200;
  static const maxTextLength = 20000;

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

  /// Reads an answer with the formatting written by [formatJson]. Formatting
  /// that cannot be read is left out, so the text always shows.
  factory WrittenAnswer.fromFormat({
    required String title,
    required String text,
    String? formatJson,
  }) {
    final styles = List.filled(text.length, const AnswerStyle());
    var align = TextAlign.justify;
    try {
      final format = jsonDecode(formatJson ?? '{}') as Map<String, dynamic>;
      align = TextAlign.values.asNameMap()[format['align']] ?? align;
      for (final run in format['runs'] as List<dynamic>? ?? const []) {
        final json = run as Map<String, dynamic>;
        styles.fillRange(
          json['start'] as int,
          json['end'] as int,
          AnswerStyle.fromJson(json),
        );
      }
    } on FormatException {
      // Not JSON.
    } on TypeError {
      // Not the expected fields.
    } on RangeError {
      // Positions outside the text.
    }
    return WrittenAnswer(
      title: title,
      text: text,
      styles: styles,
      align: align,
    );
  }

  bool get isEmpty => title.trim().isEmpty && text.trim().isEmpty;

  /// The formatting as JSON, for the backend. Only styled parts are listed:
  /// `{"align":"left","runs":[{"start":0,"end":5,"bold":true}]}`. Positions
  /// count UTF-16 code units, and colors look like "#1E7F5C".
  String get formatJson {
    final runs = <Map<String, Object>>[];
    var start = 0;
    for (var i = 1; i <= styles.length; i++) {
      if (i < styles.length && styles[i] == styles[start]) continue;
      final style = styles[start].toJson();
      if (style.isNotEmpty) runs.add({'start': start, 'end': i, ...style});
      start = i;
    }
    return jsonEncode({'align': align.name, 'runs': runs});
  }
}

/// 101000 becomes "99 KB", 1572864 becomes "1.5 MB".
String formatFileSize(int bytes) {
  const megabyte = 1024 * 1024;
  if (bytes < megabyte) return t('{size} KB', {'size': (bytes / 1024).ceil()});
  final size = (bytes / megabyte).toStringAsFixed(1);
  return t('{size} MB', {'size': size.replaceFirst('.0', '')});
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

/// Homework that is being prepared and has not been sent yet: the answer of a
/// student, or the instructions of a teacher.
class HomeworkDraft {
  final WrittenAnswer answer;
  final List<XFile> photos;
  final HomeworkPdf? pdf;

  /// Files that the backend has already, when a teacher changes an assignment.
  final List<SubmittedFile> sentFiles;

  /// The group that gets the homework. Only for teachers.
  final String? groupId;

  /// The last day to send the homework. Only for teachers.
  final DateTime? dueDate;

  const HomeworkDraft({
    this.answer = const WrittenAnswer(),
    this.photos = const [],
    this.pdf,
    this.sentFiles = const [],
    this.groupId,
    this.dueDate,
  });

  /// [pdf] is a function so that it can also be set to null.
  HomeworkDraft copyWith({
    WrittenAnswer? answer,
    List<XFile>? photos,
    HomeworkPdf? Function()? pdf,
    List<SubmittedFile>? sentFiles,
    String? groupId,
    DateTime? dueDate,
  }) => HomeworkDraft(
    answer: answer ?? this.answer,
    photos: photos ?? this.photos,
    pdf: pdf == null ? this.pdf : pdf(),
    sentFiles: sentFiles ?? this.sentFiles,
    groupId: groupId ?? this.groupId,
    dueDate: dueDate ?? this.dueDate,
  );

  int get fileCount => sentFiles.length + photos.length + (pdf == null ? 0 : 1);

  /// Whether there is nothing to send. A title alone is not an answer.
  bool get isEmpty => answer.text.trim().isEmpty && fileCount == 0;
}
