import 'package:flutter/widgets.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_message_page.dart';
import '../../../../core/widgets/app_state_message.dart';

/// From the Figma frame "HW groups Empty".
class NoGroupsPage extends StatelessWidget {
  const NoGroupsPage({super.key});

  @override
  Widget build(BuildContext context) => AppMessagePage(
    top: 150,
    message: AppStateMessage(
      imagePath: 'assets/images/state_no_classes.png',
      imageSize: const Size(180, 149.5),
      title: t('No groups found'),
      message: t("The admin didn't create your groups yet"),
    ),
  );
}
