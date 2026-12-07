import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/services/crashlytics_service.dart';

void main() {
  testWidgets('Debug keeps the existing Flutter and Dart error handlers', (
    tester,
  ) async {
    final flutterHandler = FlutterError.onError;
    final dartHandler = PlatformDispatcher.instance.onError;

    CrashlyticsService.configure();

    expect(FlutterError.onError, same(flutterHandler));
    expect(PlatformDispatcher.instance.onError, same(dartHandler));
    final error = StateError('Debug error');
    FlutterError.reportError(FlutterErrorDetails(exception: error));
    expect(tester.takeException(), same(error));

    await CrashlyticsService.recordHandledError(
      error,
      StackTrace.current,
      reason: 'debug_probe',
    );
  });
}
