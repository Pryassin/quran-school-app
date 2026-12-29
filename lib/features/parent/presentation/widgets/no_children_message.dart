import 'package:flutter/widgets.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_state_message.dart';

/// Shown when the school did not link a child to the parent.
class NoChildrenMessage extends AppStateMessage {
  static String get text => t("The admin didn't link your children yet");

  NoChildrenMessage({super.key})
    : super(
        imagePath: 'assets/images/state_no_classes.png',
        imageSize: const Size(180, 150),
        title: t('No children found'),
        message: text,
      );
}
