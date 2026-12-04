import 'dart:async';

import '../../core/services/logger_service.dart';
import '../../core/storage/training_database.dart';
import '../../core/sync/firestore_sync_data_source.dart';
import '../../core/sync/pending_changes_data_source.dart';
import '../../core/sync/sync_metadata_data_source.dart';

typedef PreparedSyncDocument = ({
  bool isDeleted,
  Future<void> Function() apply,
});

/// Runs a single training sync cycle for the ready account in the foreground.
final class SyncService {
  SyncService(
    this._database,
    this._outbox,
    this._metadata,
    this._cloud,
    Map<
      String,
      Function(String uid, String documentId, Map<String, Object?> data)
    >
    collections, {
    required this._currentUserId,
    required this._watchInternet,
  }) : _collections = Map.unmodifiable(collections);

  static const _batchSize = 32;
  static const _retryDelay = Duration(seconds: 30);

  final TrainingDatabase _database;
  final PendingChangesDataSource _outbox;
  final SyncMetadataDataSource _metadata;
  final FirestoreSyncDataSource _cloud;
  final Map<
    String,
    Function(String uid, String documentId, Map<String, Object?> data)
  >
  _collections;
  final String? Function() _currentUserId;
  final Stream<bool> Function() _watchInternet;

  _Session? _session;
  Timer? _retryTimer;
  StreamSubscription<bool>? _internet;
  Object? _internetListener;
  bool _foreground = false;
  bool _online = false;
  bool _running = false;

  void setAccount(String? uid) {
    if (_session?.uid == uid) return;
    final previous = _session;
    _session = null;
    _stopInternet();
    _cancelRetry();
    unawaited(previous?.pending.cancel());
    if (uid == null) return;

    final session = _Session(uid, _collections.keys);
    _session = session;
    session.pending = _outbox
        .watchPending(uid)
        .listen(
          (hasPending) {
            if (!_isCurrent(session)) return;
            session.pushRequested = hasPending;
            _schedule();
          },
          onError: (Object error, StackTrace stack) {
            if (!_isCurrent(session)) return;
            _reportUnexpected('watch outbox', error, stack);
            session.pushRequested = true;
            session.retryNeeded = true;
            _schedule();
          },
        );
    _schedule();
  }

  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    if (!foreground) {
      _stopInternet();
      _cancelRetry();
      return;
    }
    if (_session case final session?) {
      session.pushRequested = true;
      session.pulls.addAll(_collections.keys);
      session.retryNeeded = false;
    }
    _schedule();
  }

  void stop() {
    setForeground(false);
    setAccount(null);
  }

  void _schedule() {
    final session = _session;
    if (session == null || !_foreground || !_isCurrent(session) || _running) {
      return;
    }
    if (!session.hasWork) {
      session.retryNeeded = false;
      _cancelRetry();
      _stopInternet();
      return;
    }
    _listenToInternet(session);
    if (session.retryNeeded) {
      if (_online) {
        _retryTimer ??= Timer(_retryDelay, () {
          _retryTimer = null;
          session.retryNeeded = false;
          _schedule();
        });
      }
      return;
    }
    if (session.reactivated && !_online) return;
    unawaited(_run(session));
  }

  void _listenToInternet(_Session session) {
    if (_internet != null) return;
    final listener = Object();
    _internetListener = listener;
    bool isListening() =>
        identical(_internetListener, listener) && _isCurrent(session);
    _internet = _watchInternet().listen(
      (online) {
        if (!isListening()) return;
        if (_online == online) return;
        _online = online;
        if (online) {
          session.retryNeeded = false;
        } else {
          _cancelRetry();
        }
        _schedule();
      },
      onError: (Object error, StackTrace stack) {
        if (!isListening()) return;
        _online = false;
        _cancelRetry();
        _reportUnexpected('check internet', error, stack);
      },
    );
  }

  Future<void> _run(_Session session) async {
    _running = true;
    try {
      if (!session.reactivated) {
        await _commit(session, () => _outbox.reactivateBlocked(session.uid));
        session.reactivated = true;
        session.pushRequested = true;
      }
      if (!_canStartNetwork(session)) return;

      var canPull = true;
      if (session.pushRequested) {
        session.pushRequested = false;
        try {
          await _push(session);
        } on FirestoreSyncFailure catch (error) {
          session.pushRequested = true;
          session.retryNeeded = true;
          canPull = error.code != 'unauthenticated';
          _reportCloudFailure('push paused', error);
        } catch (_) {
          session.pushRequested = true;
          rethrow;
        }
      }

      if (canPull) {
        // Consume a snapshot so a resume during this pass can request all groups
        // again without a late result clearing that request.
        final pulls = session.pulls.toList(growable: false);
        session.pulls.clear();
        for (var index = 0; index < pulls.length; index++) {
          if (!_canStartNetwork(session)) {
            session.pulls.addAll(pulls.skip(index));
            break;
          }
          final collection = pulls[index];
          try {
            await _pull(session, collection);
          } on FirestoreSyncFailure catch (error) {
            _reportCloudFailure('pull $collection', error);
            if (!error.rejectsPull) {
              session.pulls.add(collection);
              session.retryNeeded = true;
            }
            if (error.code == 'unauthenticated') {
              session.pulls.addAll(pulls.skip(index + 1));
              break;
            }
          } on _SessionEnded {
            rethrow;
          } catch (error, stack) {
            _reportUnexpected('pull $collection', error, stack);
            session.pulls.add(collection);
            session.retryNeeded = true;
          }
        }
      }
    } on _SessionEnded {
      // Its replacement owns any future work, even when the UID is the same.
    } catch (error, stack) {
      _reportUnexpected('run', error, stack);
      session.retryNeeded = true;
    } finally {
      _running = false;
      _schedule();
    }
  }

  Future<void> _push(_Session session) async {
    final batch = await _outbox.readBatch(session.uid, _batchSize);
    for (final change in batch) {
      if (!_canStartNetwork(session)) {
        session.pushRequested = true;
        return;
      }
      if (!await _outbox.isCurrent(change)) continue;
      if (!_canStartNetwork(session)) {
        session.pushRequested = true;
        return;
      }
      if (!_collections.containsKey(change.collection)) {
        LoggerService.error(
          'Pending training change has an unregistered collection.',
        );
        await _commit(session, () => _outbox.block(change));
        continue;
      }

      final Map<String, Object?> payload;
      try {
        payload = _outbox.decodePayload(change);
      } on FormatException {
        LoggerService.error('Pending training change has an invalid payload.');
        await _commit(session, () => _outbox.block(change));
        continue;
      }

      try {
        final sent = await _cloud.write(
          session.uid,
          change.collection,
          change.documentId,
          payload,
          canStart: () => _canStartNetwork(session),
        );
        if (!sent) {
          session.pushRequested = true;
          return;
        }
        await _commit(session, () => _outbox.acknowledge(change));
      } on FirestoreSyncFailure catch (error) {
        _requireCurrent(session);
        if (!error.rejectsDocument) rethrow;
        if (error.code == 'permission-denied' && _canStartNetwork(session)) {
          if (await _confirmDeletion(session, change)) continue;
        }
        await _commit(session, () => _outbox.block(change));
        LoggerService.warning(
          'Training change rejected for ${change.collection} (${error.code}).',
        );
      }
    }
    if (batch.length == _batchSize) session.pushRequested = true;
  }

  Future<bool> _confirmDeletion(_Session session, PendingChange change) async {
    final CloudSyncDocument? document;
    try {
      document = await _cloud.readDocument(
        session.uid,
        change.collection,
        change.documentId,
      );
    } on FirestoreSyncFailure catch (error) {
      LoggerService.warning(
        'Training deletion could not be verified (${error.code}).',
      );
      return false;
    }
    _requireCurrent(session);
    if (document == null) return false;
    if (document.updatedAt == null || document.id != change.documentId) {
      LoggerService.error(
        'Training deletion check returned an invalid document.',
      );
      return false;
    }
    final incoming = _collections[change.collection]!(
      session.uid,
      change.documentId,
      document.data,
    );
    if (incoming == null) {
      LoggerService.error('Training deletion check returned invalid data.');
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
    if (!_canStartNetwork(session)) {
      session.pulls.add(collection);
      return;
    }
    final documents = await _cloud.pull(session.uid, collection, previous);
    if (documents.isEmpty) return;

    final prepare = _collections[collection]!;
    await _commit(session, () async {
      var latest = previous;
      var hasUntrustedTimestamp = false;
      var invalidCount = 0;
      for (final document in documents) {
        final timestamp = document.updatedAt;
        if (timestamp == null) {
          hasUntrustedTimestamp = true;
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
      if (!hasUntrustedTimestamp && latest != null && latest != previous) {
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
    if (incoming.isDeleted) {
      await incoming.apply();
      await _outbox.removeForRemoteDeletion(uid, collection, id);
    } else if (!await _outbox.contains(uid, collection, id)) {
      await incoming.apply();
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

  bool _canStartNetwork(_Session session) =>
      _foreground && _online && _isCurrent(session);

  bool _isCurrent(_Session session) =>
      identical(_session, session) && _currentUserId() == session.uid;

  void _requireCurrent(_Session session) {
    if (!_isCurrent(session)) throw const _SessionEnded();
  }

  void _stopInternet() {
    _internetListener = null;
    _online = false;
    unawaited(_internet?.cancel());
    _internet = null;
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _reportUnexpected(String operation, Object error, StackTrace stack) {
    LoggerService.error(
      'Training sync $operation failed (${error.runtimeType}).',
      null,
      stack,
    );
  }

  void _reportCloudFailure(String operation, FirestoreSyncFailure error) {
    final message = 'Training sync $operation (${error.code}).';
    if (const {'internal', 'unknown', 'data-loss'}.contains(error.code)) {
      LoggerService.error(message);
    } else {
      LoggerService.warning(message);
    }
  }
}

final class _Session {
  _Session(this.uid, Iterable<String> collections)
    : pulls = collections.toSet();

  final String uid;
  final Set<String> pulls;
  late final StreamSubscription<bool> pending;

  bool pushRequested = true;
  bool reactivated = false;
  bool retryNeeded = false;

  bool get hasWork => !reactivated || pushRequested || pulls.isNotEmpty;
}

final class _SessionEnded implements Exception {
  const _SessionEnded();
}
