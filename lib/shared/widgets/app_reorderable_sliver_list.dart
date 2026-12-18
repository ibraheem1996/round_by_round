import 'package:material_ui/material_ui.dart';

import '../design_system/app_icon_sizes.dart';

/// A compact reorderable list with both drag and keyboard-accessible handles.
class AppReorderableSliverList extends StatelessWidget {
  const AppReorderableSliverList({
    required this.itemCount,
    required this.itemBuilder,
    required this.onReorder,
    required this.handleLabel,
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index, Widget handle)
  itemBuilder;
  final void Function(int fromIndex, int toIndex) onReorder;
  final String handleLabel;

  @override
  Widget build(BuildContext context) {
    final localizations = WidgetsLocalizations.of(context);
    return SliverReorderableList(
      itemCount: itemCount,
      onReorderItem: onReorder,
      proxyDecorator: (child, _, _) =>
          Material(color: Colors.transparent, elevation: 4, child: child),
      itemBuilder: (context, index) {
        final handle = ReorderableDragStartListener(
          index: index,
          child: PopupMenuButton<int>(
            tooltip: handleLabel,
            iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
            icon: Icon(
              Icons.drag_handle,
              size: AppIconSizes.toolbarControl(context),
              applyTextScaling: false,
            ),
            onSelected: (destination) => onReorder(index, destination),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: index - 1,
                enabled: index > 0,
                child: Text(localizations.reorderItemUp),
              ),
              PopupMenuItem(
                value: index + 1,
                enabled: index < itemCount - 1,
                child: Text(localizations.reorderItemDown),
              ),
            ],
          ),
        );
        return itemBuilder(context, index, handle);
      },
    );
  }
}
