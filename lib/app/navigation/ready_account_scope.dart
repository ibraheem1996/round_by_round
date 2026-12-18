import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../startup/app_entry_cubit.dart';
import '../startup/app_entry_state.dart';
import '../startup/startup_page.dart';

/// Remounts route-owned providers whenever the ready account changes.
class ReadyAccountScope extends StatelessWidget {
  const ReadyAccountScope({required this.builder, super.key});

  final Widget Function(String uid) builder;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppEntryCubit, AppEntryState, String?>(
      selector: (state) => switch (state) {
        EntryReady(:final uid) => uid,
        _ => null,
      },
      builder: (_, uid) {
        if (uid == null) return const StartupPage(checkingAccount: true);

        return KeyedSubtree(key: ValueKey(uid), child: builder(uid));
      },
    );
  }
}
