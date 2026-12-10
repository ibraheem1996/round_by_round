import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class RouteNotFoundPage extends StatelessWidget {
  const RouteNotFoundPage({required this.onBackToStart, super.key});

  final VoidCallback onBackToStart;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: OverflowBar(
              alignment: MainAxisAlignment.start,
              overflowAlignment: OverflowBarAlignment.start,
              children: [
                Text(strings.pageNotFound),
                TextButton(
                  onPressed: onBackToStart,
                  child: Text(strings.backToStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
