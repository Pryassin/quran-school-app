import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_load_error.dart';
import 'app_screen_header.dart';

/// A screen whose content is loaded: shows [skeleton] at first, and a "Try
/// again" action when loading failed. Loaded content stays during a refresh.
class AppAsyncScreen<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final String title;
  final VoidCallback onBack;
  final Widget skeleton;
  final String errorMessage;
  final VoidCallback onRetry;

  /// Builds the content below the header.
  final Widget Function(T data) builder;

  /// Whether the content is below the plain header. If not, [builder] fills
  /// the whole screen and adds its own. Always true by default.
  final bool Function(T data)? hasHeader;

  const AppAsyncScreen({
    super.key,
    required this.value,
    required this.title,
    required this.onBack,
    required this.skeleton,
    required this.errorMessage,
    required this.onRetry,
    required this.builder,
    this.hasHeader,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Scaffold(
      body: switch (value) {
        AsyncValue(hasValue: true) => _loaded(value.requireValue),
        AsyncValue(isLoading: true) => SafeArea(bottom: false, child: skeleton),
        _ => _belowHeader(
          AppLoadError(
            error: value.error,
            message: errorMessage,
            onRetry: onRetry,
          ),
        ),
      },
    );
  }

  Widget _loaded(T data) {
    final content = builder(data);
    return (hasHeader?.call(data) ?? true) ? _belowHeader(content) : content;
  }

  Widget _belowHeader(Widget content) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppScreenHeader(title: title, onBack: onBack),
        Expanded(child: content),
      ],
    ),
  );
}
