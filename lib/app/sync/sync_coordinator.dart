import 'dart:async';
import 'dart:math';

import '../../core/services/logger_service.dart';
import '../../core/sync/feature_sync.dart';

/// Schedules training sync for the ready account while the app is active.
final class SyncCoordinator {
  SyncCoordinator(
    List<FeatureSync Function(SyncSession)> features, {
    required this._currentUserId,
    this._now = DateTime.now,
  }) : _features = List.unmodifiable(features);

  static const _sendRounds = 8;

  final List<FeatureSync Function(SyncSession)> _features;
  final String? Function() _currentUserId;
  final DateTime Function() _now;

  _ActiveSession? _session;
  Timer? _retryTimer;
  bool _foreground = false;
  bool _running = false;

  void setAccount(String? uid) {
    if (_session?.uid == uid) return;
    final previous = _session;
    _session = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    if (previous != null) {
      for (final work in previous.work) {
        unawaited(work.subscription.cancel());
      }
    }
    if (uid == null) return;

    final active = _ActiveSession(uid);
    _session = active;
    final session = SyncSession(uid, () => _isCurrent(active));
    for (final create in _features) {
      final work = _FeatureWork(create(session));
      active.work.add(work);
      work.subscription = work.feature.pendingChanges.listen(
        (_) {
          if (!_isCurrent(active)) return;
          work.sendRequested = true;
          _schedule();
        },
        onError: (Object error) {
          if (_isCurrent(active)) _logFailure(work, 'watch', error);
        },
      );
    }
    _schedule();
  }

  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    if (foreground) {
      for (final work in _session?.work ?? const <_FeatureWork>[]) {
        work.sendRequested = true;
        work.sendRetry.reset();
        work.restoreRetry.reset();
      }
    }
    _schedule();
  }

  void stop() {
    setForeground(false);
    setAccount(null);
  }

  bool _isCurrent(_ActiveSession session) =>
      identical(_session, session) && _currentUserId() == session.uid;

  bool _canStart(_ActiveSession session) => _foreground && _isCurrent(session);

  void _schedule() {
    _retryTimer?.cancel();
    _retryTimer = null;
    final session = _session;
    if (session == null || _running || !_canStart(session)) return;

    final now = _now();
    DateTime? nextRetry;
    for (final work in session.work) {
      for (final retry in work.requested) {
        if (retry.isDue(now)) {
          unawaited(_run(session));
          return;
        }
        final dueAt = retry.dueAt!;
        if (nextRetry == null || dueAt.isBefore(nextRetry)) nextRetry = dueAt;
      }
    }
    if (nextRetry != null) {
      _retryTimer = Timer(nextRetry.difference(now), _schedule);
    }
  }

  Future<void> _run(_ActiveSession session) async {
    _running = true;
    try {
      await _sendBatch(session);
      await _restoreDue(session);
    } finally {
      _running = false;
      _schedule();
    }
  }

  Future<void> _sendBatch(_ActiveSession session) async {
    // Writes go first. The bounded batch gives restore a turn under sustained edits.
    for (var round = 0; round < _sendRounds; round++) {
      var attemptedSend = false;
      for (final work in session.work) {
        if (!_canStart(session)) return;
        if (!work.sendRequested || !work.sendRetry.isDue(_now())) continue;

        attemptedSend = true;
        work.sendRequested = false;
        try {
          final sent = await work.feature.sendNext();
          if (!_isCurrent(session)) return;
          if (sent) work.sendRequested = true;
          work.sendRetry.reset();
        } catch (error) {
          if (!_isCurrent(session)) return;
          work.sendRequested = true;
          work.sendRetry.defer(_now());
          _logFailure(work, 'send', error);
        }
      }
      if (!attemptedSend) return;
    }
  }

  Future<void> _restoreDue(_ActiveSession session) async {
    for (final work in session.work) {
      if (!_canStart(session)) return;
      if (work.restoreResult != null || !work.restoreRetry.isDue(_now())) {
        continue;
      }
      try {
        final result = await work.feature.restore();
        if (!_isCurrent(session)) return;
        work.restoreResult = result;
      } catch (error) {
        if (!_isCurrent(session)) return;
        work.restoreRetry.defer(_now());
        _logFailure(work, 'restore', error);
      }
    }
  }

  void _logFailure(_FeatureWork work, String operation, Object error) {
    LoggerService.warning(
      '${work.feature.runtimeType} $operation failed (${error.runtimeType}).',
    );
  }
}

final class _ActiveSession {
  _ActiveSession(this.uid);

  final String uid;
  final work = <_FeatureWork>[];
}

final class _FeatureWork {
  _FeatureWork(this.feature);

  final FeatureSync feature;
  late final StreamSubscription<void> subscription;
  final sendRetry = _Retry();
  final restoreRetry = _Retry();
  bool sendRequested = true;
  RestoreResult? restoreResult;

  Iterable<_Retry> get requested => [
    if (sendRequested) sendRetry,
    if (restoreResult == null) restoreRetry,
  ];
}

final class _Retry {
  DateTime? dueAt;
  int _seconds = 2;

  bool isDue(DateTime now) => dueAt == null || !dueAt!.isAfter(now);

  void reset() {
    dueAt = null;
    _seconds = 2;
  }

  void defer(DateTime now) {
    dueAt = now.add(Duration(seconds: _seconds));
    _seconds = min(_seconds * 2, 300);
  }
}
