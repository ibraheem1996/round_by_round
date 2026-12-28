import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_by_round/shared/widgets/app_button.dart';

void main() {
  testWidgets('sizes the iOS 26 toolbar button from its content', (
    tester,
  ) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOSVersionOverride = 26;
    addTearDown(() {
      PlatformInfo.debugIsIOSOverride = null;
      PlatformInfo.debugIOSVersionOverride = null;
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: const [
              AppButton.toolbar(label: 'Finish and save', onPressed: null),
            ],
          ),
        ),
      ),
    );

    final nativeButton = find.byType(IOS26Button);
    expect(tester.widget<IOS26Button>(nativeButton).isChildMode, isTrue);
    expect(tester.getSize(nativeButton).width.isFinite, isTrue);
    expect(tester.takeException(), isNull);
  });
}
