import 'package:flutter/widgets.dart';

import '../../../../core/widgets/app_state_message.dart';

/// Shown when the school did not link a child to the parent.
class NoChildrenMessage extends AppStateMessage {
  static const text = "The admin didn't link your children yet";

  const NoChildrenMessage({super.key})
    : super(
        imagePath: 'assets/images/state_no_classes.png',
        imageSize: const Size(180, 150),
        title: 'No children found',
        message: text,
      );
}
