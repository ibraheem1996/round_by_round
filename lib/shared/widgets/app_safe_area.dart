import 'package:material_ui/material_ui.dart';
import 'package:native_device_orientation/native_device_orientation.dart';

class AppSafeArea extends StatelessWidget {
  const AppSafeArea({required this.child, this.top = true, super.key});

  final Widget child;
  final bool top;

  @override
  Widget build(BuildContext context) {
    return NativeDeviceOrientedWidget(
      useSensor: false,

      portrait: (_) => SafeArea(top: top, child: child),

      landscapeLeft: (_) => SafeArea(
        top: false,
        bottom: true,
        left: true,
        right: false,
        child: child,
      ),

      landscapeRight: (_) => SafeArea(
        top: false,
        bottom: true,
        left: false,
        right: true,
        child: child,
      ),

      fallback: (_) => SafeArea(top: top, child: child),
    );
  }
}
