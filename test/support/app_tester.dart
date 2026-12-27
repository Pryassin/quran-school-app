import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/app.dart';

extension AppTester on WidgetTester {
  /// Starts the app and waits until Home is ready.
  Future<void> openApp(ProviderContainer container) async {
    await pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AssahabaApp(),
      ),
    );
    await pumpAndSettle();
  }

  /// Taps [text], which may be below the visible part of the page. Stops at
  /// the first frames after it, while the next page still loads.
  Future<void> tapText(String text) async {
    await ensureVisible(find.text(text));
    await pumpAndSettle();
    await tap(find.text(text));
    await pump();
    await pump();
  }

  /// Scrolls a page with a button at the bottom until [text] is built.
  Future<void> scrollToText(String text) => scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );

  /// A phone of 320 x 568 with text twice as large.
  void useSmallPhone() {
    view.physicalSize = const Size(320, 568);
    view.devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
  }
}
