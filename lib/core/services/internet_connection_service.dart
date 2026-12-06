import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import 'logger_service.dart';

@lazySingleton
final class InternetConnectionService {
  final _checker = InternetConnection.createInstance(
    checkInterval: const Duration(seconds: 15),
  );

  final _status = ValueNotifier<bool>(false);

  StreamSubscription<InternetStatus>? _subscription;

  bool get isOnline => _status.value;

  ValueListenable<bool> get status => _status;

  void start() {
    if (_subscription != null) return;

    _subscription = _checker.onStatusChange.listen(
      (status) {
        _status.value = status == InternetStatus.connected;
      },
      onError: (Object error, StackTrace stack) {
        _status.value = false;
        LoggerService.error('Internet monitoring failed.', error, stack);
      },
      onDone: () {
        _subscription = null;
        _status.value = false;
        LoggerService.warning('Internet monitoring stream ended unexpectedly.');
      },
    );
  }

  Future<void> stop() async {
    final subscription = _subscription;

    _subscription = null;
    _status.value = false;

    await subscription?.cancel();
  }

  @disposeMethod
  Future<void> dispose() async {
    await stop();
    await _checker.dispose();
    _status.dispose();
  }
}
