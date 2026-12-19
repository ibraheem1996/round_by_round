import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: AppToolbarTitle(strings.profileTab),
      ),
      body: const AppPageFrame(child: SizedBox.expand()),
    );
  }
}
