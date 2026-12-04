import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import '../../core/services/logger_service.dart';
import '../../core/storage/training_database.dart';
import '../../core/sync/firestore_sync_data_source.dart';
import '../../core/sync/pending_changes_data_source.dart';
import '../../core/sync/sync_metadata_data_source.dart';

typedef PreparedSyncDocument = ({
  bool isDeleted,
  Future<void> Function() apply,
});
typedef PrepareIncoming = PreparedSyncDocument? Function(
  String uid,
  String documentId,
  Map<String, Object?> data,
);

/// Sends and pulls training changes for the active account, one cycle at a time.
final class SyncService {
  SyncService(
    this._database,
    this._outbox,
    this._metadata,
    this._cloud,
    Map<String, PrepareIncoming> collections, {
    required this._currentUserId,
    required this._watchInternet,
  }) : _collections = Map.unmodifiable(collections);

  static const _batchSize = 32;
  static const _retryDelay = Duration(seconds: 30);

  final TrainingDatabase _database;
  final PendingChangesDataSource _outbox;
  final SyncMetadataDataSource _metadata;
  final FirestoreSyncDataSource _cloud;
  final Map<String, PrepareIncoming> _collections;
  final String? Function() _currentUserId;
  final Stream<bool> Function() _watchInternet;

  _Session? _session;
  StreamSubscription<bool>? _internet;
  Timer? _retryTimer;
  bool _foreground = false;
  bool _online = false;
  bool _running = false;

  void setAccount(String? uid) {
    if (_session?.uid == uid) return;
    final previous = _session;
    _session = null;
    unawaited(previous?.pending.cancel());
    _stopWatchingInternet();
    _cancelRetry();
    if (uid == null) return;

    final session = _Session(uid, _collections.keys.toSet());
    _session = session;
    session.pending = _outbox
        .watchPending(uid)
        .listen(
          (hasPending) {
            if (!_isCurrent(session)) return;
            session.pushRequested = hasPending;
            _wake();
          },
          onError: (Object error, StackTrace stack) {
            if (!_isCurrent(session)) return;
            _logFailure('watch outbox', error, stack);
            session.pushRequested = true;
            if (_foreground && _online) _retryLater();
            _wake();
          },
        );
    _wake();
  }

  void setLifecycle(AppLifecycleState? state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _wake();
      return;
    }
    _stopWatchingInternet();
    _cancelRetry();
    if (state != AppLifecycleState.inactive) {
      _session?.pulls.addAll(_collections.keys);
    }
  }

  void stop() {
    _foreground = false;
    setAccount(null);
  }

  void _wake() {
    final session = _session;
    if (session == null || !_foreground || _running || !_isCurrent(session)) {
      return;
    }
    if (!session.hasWork) {
      _stopWatchingInternet();
      _cancelRetry();
      return;
    }
    if (_retryTimer != null) return;
    final startingMonitor = _internet == null;
    if (startingMonitor) _startWatchingInternet(session);
    // Try local reactivation on entry. If it fails offline, wait for a new connection.
    if (_online || (startingMonitor && !session.reactivated)) {
      unawaited(_run(session));
    }
  }

  void _startWatchingInternet(_Session session) {
    late final StreamSubscription<bool> subscription;
    void onDone() {
      if (!identical(_internet, subscription)) return;
      _stopWatchingInternet();
      if (_foreground && _isCurrent(session)) _retryLater();
    }

    subscription = _watchInternet().listen(
      (online) {
        if (!identical(_internet, subscription) || _online == online) return;
        _online = online;
        if (!online) _cancelRetry();
        _wake();
      },
      onError: (Object error, StackTrace stack) {
        _logFailure('check internet', error, stack);
        onDone();
      },
      onDone: onDone,
    );
    _internet = subscription;
  }

  Future<void> _run(_Session session) async {
    _running = true;
    var retry = false;
    try {
      if (!session.reactivated) {
        await _commit(session, () => _outbox.reactivateBlocked(session.uid));
        session.reactivated = true;
        session.pushRequested = true;
      }
      if (!_canUseNetwork(session)) return;

      if (session.pushRequested) {
        session.pushRequested = false;
        try {
          await _push(session);
        } catch (error, stack) {
          _requireCurrent(session);
          session.pushRequested = true;
          if (error is! FirestoreSyncFailure) rethrow;
          _logFailure('push', error, stack);
          retry = true;
          if (error.code == 'unauthenticated') return;
        }
      }

      for (final collection in session.pulls.toList()) {
        if (!_canUseNetwork(session)) break;
        // A background transition during the read can request the group again.
        session.pulls.remove(collection);
        try {
          await _pull(session, collection);
        } catch (error, stack) {
          _requireCurrent(session);
          _logFailure('pull $collection', error, stack);
          if (error is FirestoreSyncFailure && error.rejectsPull) continue;
          session.pulls.add(collection);
          retry = true;
          if (error is FirestoreSyncFailure &&
              error.code == 'unauthenticated') {
            break;
          }
        }
      }
    } on _SessionEnded {
      // A late response belongs to its original session, even for the same UID.
    } catch (error, stack) {
      _logFailure('run', error, stack);
      retry = true;
    } finally {
      if (retry && _canUseNetwork(session)) _retryLater();
      _running = false;
      _wake();
    }
  }

  Future<void> _push(_Session session) async {
    final batch = await _outbox.readBatch(session.uid, _batchSize);
    for (final change in batch) {
      final current = await _outbox.isCurrent(change);
      if (!_canUseNetwork(session)) {
        session.pushRequested = true;
        return;
      }
      if (!current) continue;

      final prepare = _collections[change.collection];
      if (prepare == null) {
        LoggerService.error('Unregistered collection in the training outbox.');
        await _commit(session, () => _outbox.block(change));
        continue;
      }
      final Map<String, Object?> payload;
      try {
        payload = _outbox.decodePayload(change);
      } on FormatException {
        LoggerService.error('Invalid payload in the training outbox.');
        await _commit(session, () => _outbox.block(change));
        continue;
      }

      try {
        final sent = await _cloud.write(
          session.uid,
          change.collection,
          change.documentId,
          payload,
          canStart: () => _canUseNetwork(session),
        );
        if (!sent) {
          session.pushRequested = true;
          return;
        }
        await _commit(session, () => _outbox.acknowledge(change));
      } on FirestoreSyncFailure catch (error, stack) {
        if (!error.rejectsDocument) rethrow;
        if (error.code == 'permission-denied' &&
            _canUseNetwork(session) &&
            await _confirmDeletion(session, change, prepare)) {
          continue;
        }
        await _commit(session, () => _outbox.block(change));
        _logFailure('write ${change.collection}', error, stack);
      }
    }
    if (batch.length == _batchSize) session.pushRequested = true;
  }

  Future<bool> _confirmDeletion(
    _Session session,
    PendingChange change,
    PrepareIncoming prepare,
  ) async {
    final CloudSyncDocument? document;
    try {
      document = await _cloud.readDocument(
        session.uid,
        change.collection,
        change.documentId,
      );
    } on FirestoreSyncFailure catch (error, stack) {
      _logFailure('confirm deletion', error, stack);
      return false;
    }
    if (document == null) return false;
    final incoming =
        document.updatedAt == null || document.id != change.documentId
        ? null
        : prepare(session.uid, change.documentId, document.data);
    if (incoming == null) {
      LoggerService.error(
        'Invalid document returned while confirming a training deletion.',
      );
      return false;
    }
    if (!incoming.isDeleted) return false;
    await _commit(
      session,
      () => _apply(session.uid, change.collection, change.documentId, incoming),
    );
    return true;
  }

  Future<void> _pull(_Session session, String collection) async {
    final previous = await _metadata.read(session.uid, collection);
    if (!_canUseNetwork(session)) {
      session.pulls.add(collection);
      return;
    }
    final documents = await _cloud.pull(session.uid, collection, previous);
    if (documents.isEmpty) return;

    final prepare = _collections[collection]!;
    await _commit(session, () async {
      var latest = previous;
      var canAdvance = true;
      var invalidCount = 0;
      for (final document in documents) {
        final timestamp = document.updatedAt;
        if (timestamp == null) {
          canAdvance = false;
          invalidCount++;
          continue;
        }
        if (latest == null || timestamp > latest) latest = timestamp;
        final incoming = prepare(session.uid, document.id, document.data);
        if (incoming == null) {
          invalidCount++;
          continue;
        }
        await _apply(session.uid, collection, document.id, incoming);
      }
      if (canAdvance && latest != null && latest != previous) {
        await _metadata.save(session.uid, collection, latest);
      }
      if (invalidCount > 0) {
        LoggerService.error(
          'Skipped $invalidCount invalid training documents in $collection.',
        );
      }
    });
  }

  Future<void> _apply(
    String uid,
    String collection,
    String id,
    PreparedSyncDocument incoming,
  ) async {
    if (!incoming.isDeleted && await _outbox.contains(uid, collection, id)) {
      return;
    }
    await incoming.apply();
    if (incoming.isDeleted) {
      await _outbox.removeForRemoteDeletion(uid, collection, id);
    }
  }

  Future<void> _commit(_Session session, Future<void> Function() write) {
    _requireCurrent(session);
    return _database.transaction(() async {
      _requireCurrent(session);
      await write();
      _requireCurrent(session);
    });
  }

  bool _canUseNetwork(_Session session) =>
      _foreground && _online && _isCurrent(session);

  bool _isCurrent(_Session session) =>
      identical(_session, session) && _currentUserId() == session.uid;

  void _requireCurrent(_Session session) {
    if (!_isCurrent(session)) throw const _SessionEnded();
  }

  void _stopWatchingInternet() {
    final subscription = _internet;
    _internet = null;
    _online = false;
    unawaited(subscription?.cancel());
  }

  void _retryLater() {
    _retryTimer ??= Timer(_retryDelay, () {
      _retryTimer = null;
      _wake();
    });
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _logFailure(String operation, Object error, StackTrace stack) {
    if (error is FirestoreSyncFailure) {
      final message = 'Training sync $operation (${error.code}).';
      if (const {'internal', 'unknown', 'data-loss'}.contains(error.code)) {
        LoggerService.error(message);
      } else {
        LoggerService.warning(message);
      }
      return;
    }
    LoggerService.error(
      'Training sync $operation failed (${error.runtimeType}).',
      null,
      stack,
    );
  }
}

final class _Session {
  _Session(this.uid, this.pulls);

  final String uid;
  final Set<String> pulls;
  late final StreamSubscription<bool> pending;

  bool pushRequested = true;
  bool reactivated = false;

  bool get hasWork => !reactivated || pushRequested || pulls.isNotEmpty;
}

final class _SessionEnded implements Exception {
  const _SessionEnded();
}
