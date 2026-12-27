import 'package:flutter/material.dart';

extension AppMessenger on ScaffoldMessengerState {
  /// Shows [message] at the bottom, in place of the one that is there.
  void showMessage(String message) => this
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
