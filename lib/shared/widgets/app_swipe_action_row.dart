import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

class AppSwipeActionRow extends StatelessWidget {
  const AppSwipeActionRow({
    required this.action,
    required this.child,
    this.enabled = true,
    this.actionExtentRatio = 0.20,
    super.key,
  });

  final Widget action;
  final Widget child;
  final bool enabled;
  final double actionExtentRatio;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      enabled: enabled,
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: actionExtentRatio,
        children: [
          Expanded(
            child: SizedBox.expand(
              child: IgnorePointer(ignoring: !enabled, child: action),
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}
