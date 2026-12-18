import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page_frame.dart';
import '../../../shared/widgets/app_toolbar_title.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: AppToolbarTitle(strings.historyTab),
      ),
      body: const AppPageFrame(child: SizedBox.expand()),
    );
  }
}
