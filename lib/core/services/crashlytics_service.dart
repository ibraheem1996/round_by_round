import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Sends application error reports when the native Release build enables them.
class CrashlyticsService {
  CrashlyticsService._();

  static FirebaseCrashlytics? _crashlytics;
  static final _reportedReasons = <String>{};

  /// Installs the global handlers once, after Firebase has initialized.
  static void configure() {
    if (!kReleaseMode || _crashlytics != null) return;

    try {
      final crashlytics = FirebaseCrashlytics.instance;
      if (!crashlytics.isCrashlyticsCollectionEnabled) return;
      _crashlytics = crashlytics;
    } catch (_) {
      // An unavailable reporting SDK must not prevent the app from opening.
      return;
    }

    final flutterErrorHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      unawaited(
        _record(
          details.exception,
          details.stack,
          reason: 'uncaught_flutter_error',
          fatal: true,
        ),
      );
      flutterErrorHandler?.call(details);
    };

    final dispatcher = PlatformDispatcher.instance;
    final platformErrorHandler = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      unawaited(
        _record(error, stack, reason: 'uncaught_dart_error', fatal: true),
      );
      return platformErrorHandler?.call(error, stack) ?? false;
    };
  }

  /// Reports a recovered error using a fixed code with no user or training data.
  /// With [oncePerProcess], the first attempt consumes that reason.
  static Future<void> recordHandledError(
    Object error,
    StackTrace stack, {
    required String reason,
    bool oncePerProcess = false,
  }) async {
    if (_crashlytics == null) return;
    if (oncePerProcess && !_reportedReasons.add(reason)) return;
    await _record(error, stack, reason: reason, fatal: false);
  }

  static Future<void> _record(
    Object error,
    StackTrace? stack, {
    required String reason,
    required bool fatal,
  }) async {
    final crashlytics = _crashlytics;
    if (crashlytics == null) return;

    try {
      // Keep the exception type and code location. Raw exception text and
      // Flutter diagnostics can include user data.
      await crashlytics.recordError(
        error.runtimeType.toString(),
        stack,
        reason: reason,
        fatal: fatal,
      );
    } catch (_) {
      // A reporting failure must not re-enter either global handler.
    }
  }
}
