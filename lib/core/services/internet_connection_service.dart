import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

final class InternetConnectionService {
  /// The subscription owns the checker, including its HTTP client and timer.
  Stream<bool> watch() async* {
    final checker = InternetConnection.createInstance(
      checkInterval: const Duration(seconds: 15),
    );
    try {
      yield* checker.onStatusChange.map(
        (status) => status == InternetStatus.connected,
      );
    } finally {
      await checker.dispose();
    }
  }
}
