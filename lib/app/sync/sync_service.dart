import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter/foundation.dart';

import '../../core/services/crashlytics_service.dart';
import '../../core/services/logger_service.dart';
import '../../core/storage/training_database.dart';
import '../../core/sync/firestore_sync_data_source.dart';
import '../../core/sync/pending_changes_data_source.dart';
import '../../core/sync/sync_metadata_data_source.dart';

typedef PreparedSyncDocument = ({
  bool isDeleted,
  Future<void> Function() apply,
});

/// Sends and pulls training changes for the active account, one cycle at a time.
final class SyncService {
  SyncService({
    required this._database,
    required this._outbox,
    required this._metadata,
    required this._cloud,
    required Map<
      String,
      PreparedSyncDocument? Function(
        String uid,
        String documentId,
        Map<String, Object?> data,
      )
    >
    collections,
    required this._currentUserId,
    required this._internetStatus,
  }) : _collections = Map.unmodifiable(collections) {
    _internetStatus.addListener(_onInternetChanged);
  }

  static const _batchSize = 32;
  static const _retryDelay = Duration(seconds: 30);

  final TrainingDatabase _database;
  final PendingChangesDataSource _outbox;
  final SyncMetadataDataSource _metadata;
  final FirestoreSyncDataSource _cloud;
  final Map<
    String,
    PreparedSyncDocument? Function(
      String uid,
      String documentId,
      Map<String, Object?> data,
    )
  >
  _collections;
  final String? Function() _currentUserId;
  final ValueListenable<bool> _internetStatus;

  bool get _online => _internetStatus.value;

  _Session? _session;
  Timer? _retryTimer;
  bool _foreground = false;
  bool _running = false;

  void _onInternetChanged() {
    _cancelRetry();
    _wake();
  }

  void setAccount(String? uid) {
    if (_session?.uid == uid) return;
    final previous = _session;
    _session = null;
    unawaited(previous?.pending.cancel());
    _cancelRetry();
    if (uid == null) return;

    final session = _Session(uid: uid, pulls: _collections.keys.toSet());
    _session = session;
    session.pending = _outbox
        .watchHasPendingChanges(uid)
        .listen(
          (hasPending) {
            if (!_isCurrent(session)) return;

            session.pushRequested = hasPending;
            _wake();
          },
          onError: (Object error, StackTrace stack) {
            if (!_isCurrent(session)) return;

            _logFailure('watch outbox', error, stack);
            _reportFailure(session, 'sync_outbox_watch_failed', error, stack);
            session.pushRequested = true;

            if (_foreground && _online) {
              _retryLater();
            } else {
              _wake();
            }
          },
        );
  }

  void setLifecycle(AppLifecycleState? state) {
    _foreground = state == AppLifecycleState.resumed;

    if (_foreground) {
      _wake();
      return;
    }

    _cancelRetry();

    if (state != AppLifecycleState.inactive) {
      _session?.pulls.addAll(_collections.keys);
    }
  }

  void stop() {
    _internetStatus.removeListener(_onInternetChanged);

    _foreground = false;
    setAccount(null);
  }

  void _wake() {
    final session = _session;

    if (session == null || !_foreground || _running || !_isCurrent(session)) {
      return;
    }

    if (!session.hasWork) {
      _cancelRetry();
      return;
    }

    if (_retryTimer != null) return;

    if (!_online && session.reactivated) return;

    unawaited(_run(session));
  }

  Future<void> _run(_Session session) async {
    _running = true;
    var retry = false;
    try {
      if (!session.reactivated) {
        await _commit(
          session,
          () => _outbox.reactivateBlockedChanges(session.uid),
        );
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
          _reportFirestoreFailure(session, error, stack, operation: 'push');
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
          if (error is FirestoreSyncFailure) {
            _reportFirestoreFailure(session, error, stack, operation: 'pull');
          } else {
            _reportFailure(session, 'sync_pull_local_failure', error, stack);
          }
          if (error is FirestoreSyncFailure && error.rejectsPullRequest) {
            continue;
          }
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
      _reportFailure(session, 'sync_run_unexpected_failure', error, stack);
      retry = true;
    } finally {
      if (retry && _foreground && _isCurrent(session)) {
        _retryLater();
      }

      _running = false;
      _wake();
    }
  }

  Future<void> _push(_Session session) async {
    final pendingChanges = await _outbox.readPendingChanges(
      session.uid,
      _batchSize,
    );
    for (final pendingChange in pendingChanges) {
      final current = await _outbox.isCurrentPendingChange(pendingChange);
      if (!_canUseNetwork(session)) {
        session.pushRequested = true;
        return;
      }
      if (!current) continue;

      final PreparedSyncDocument? Function(
        String uid,
        String documentId,
        Map<String, Object?> data,
      )?
      prepare = _collections[pendingChange.collection];
      if (prepare == null) {
        LoggerService.error('Unregistered collection in the training outbox.');
        final blocked = await _commit(
          session,
          () => _outbox.markAsBlocked(pendingChange),
        );
        if (blocked > 0) {
          _reportFailure(
            session,
            'sync_outbox_unknown_collection',
            StateError('Unregistered outbox collection'),
            StackTrace.current,
          );
        }
        continue;
      }
      final Map<String, Object?> payload;
      try {
        payload = _outbox.decodeDocumentData(pendingChange);
      } on FormatException catch (error, stack) {
        LoggerService.error('Invalid payload in the training outbox.');
        final blocked = await _commit(
          session,
          () => _outbox.markAsBlocked(pendingChange),
        );
        if (blocked > 0) {
          _reportFailure(session, 'sync_outbox_invalid_payload', error, stack);
        }
        continue;
      }

      try {
        final sent = await _cloud.writeDocument(
          uid: session.uid,
          collection: pendingChange.collection,
          documentId: pendingChange.documentId,
          documentData: payload,
          canStartWrite: () => _canUseNetwork(session),
        );
        if (!sent) {
          session.pushRequested = true;
          return;
        }
        await _commit(session, () => _outbox.removeSyncedChange(pendingChange));
      } on FirestoreSyncFailure catch (error, stack) {
        if (!error.rejectsDocumentWrite) rethrow;
        final confirmation =
            error.code == 'permission-denied' && _canUseNetwork(session)
            ? await _confirmDeletion(session, pendingChange, prepare)
            : _DeletionConfirmation.unconfirmed;
        if (confirmation == _DeletionConfirmation.confirmed) continue;
        final blocked = await _commit(
          session,
          () => _outbox.markAsBlocked(pendingChange),
        );
        _logFailure('write ${pendingChange.collection}', error, stack);
        if (blocked > 0) {
          if (error.code == 'invalid-argument') {
            _reportFailure(
              session,
              'sync_write_invalid_argument',
              error,
              stack,
            );
          } else if (confirmation == _DeletionConfirmation.invalidDocument) {
            _reportInvalidDocument(session);
          }
        }
      }
    }
    if (pendingChanges.length == _batchSize) session.pushRequested = true;
  }

  Future<_DeletionConfirmation> _confirmDeletion(
    _Session session,
    PendingChange change,
    PreparedSyncDocument? Function(
      String uid,
      String documentId,
      Map<String, Object?> data,
    )
    prepare,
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
      return _DeletionConfirmation.unconfirmed;
    }
    if (document == null) return _DeletionConfirmation.unconfirmed;

    final incoming =
        document.updatedAt == null || document.documentId != change.documentId
        ? null
        : prepare(session.uid, change.documentId, document.documentData);

    if (incoming == null) {
      LoggerService.error(
        'Invalid document returned while confirming a training deletion.',
      );
      return _DeletionConfirmation.invalidDocument;
    }
    final isNotDeleted = !incoming.isDeleted;
    if (isNotDeleted) return _DeletionConfirmation.unconfirmed;
    await _commit(
      session,
      () => _applyRemoteDocument(
        session.uid,
        change.collection,
        change.documentId,
        incoming,
      ),
    );
    return _DeletionConfirmation.confirmed;
  }

  Future<void> _pull(_Session session, String collection) async {
    final previous = await _metadata.readLastPulledAt(session.uid, collection);
    if (!_canUseNetwork(session)) {
      session.pulls.add(collection);
      return;
    }
    final documents = await _cloud.pullDocuments(
      session.uid,
      collection,
      previous,
    );
    if (documents.isEmpty) return;

    final prepare = _collections[collection]!;
    final invalidCount = await _commit(session, () async {
      var latest = previous;

      var canAdvanceCheckpoint = true;

      var invalidCount = 0;

      for (final document in documents) {
        final timestamp = document.updatedAt;
        if (timestamp == null) {
          canAdvanceCheckpoint = false;
          invalidCount++;
          continue;
        }
        if (latest == null || timestamp > latest) latest = timestamp;
        final incoming = prepare(
          session.uid,
          document.documentId,
          document.documentData,
        );
        if (incoming == null) {
          canAdvanceCheckpoint = false;
          invalidCount++;
          continue;
        }
        final handled = await _applyRemoteDocument(
          session.uid,
          collection,
          document.documentId,
          incoming,
        );

        if (!handled) {
          canAdvanceCheckpoint = false;
        }
      }
      if (canAdvanceCheckpoint && latest != null && latest != previous) {
        await _metadata.saveLastPulledAt(session.uid, collection, latest);
      }
      if (invalidCount > 0) {
        LoggerService.error(
          'Skipped $invalidCount invalid training documents in $collection.',
        );
      }
      return invalidCount;
    });
    if (invalidCount > 0) _reportInvalidDocument(session);
  }

  Future<bool> _applyRemoteDocument(
    String uid,
    String collection,
    String id,
    PreparedSyncDocument incoming,
  ) async {
    final isDeleted = incoming.isDeleted;

    if (!isDeleted) {
      final hasLocalChange = await _outbox.hasLocalChange(uid, collection, id);

      if (hasLocalChange) return false;
    }

    await incoming.apply();

    if (isDeleted) {
      await _outbox.removeChangeForDeletedDocument(uid, collection, id);
    }

    return true;
  }

  Future<T> _commit<T>(_Session session, Future<T> Function() write) {
    _requireCurrent(session);
    return _database.transaction(() async {
      _requireCurrent(session);
      final result = await write();
      _requireCurrent(session);
      return result;
    });
  }

  bool _canUseNetwork(_Session session) =>
      _foreground && _online && _isCurrent(session);

  bool _isCurrent(_Session session) =>
      identical(_session, session) && _currentUserId() == session.uid;

  void _requireCurrent(_Session session) {
    if (!_isCurrent(session)) throw const _SessionEnded();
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

  void _reportFirestoreFailure(
    _Session session,
    FirestoreSyncFailure error,
    StackTrace stack, {
    required String operation,
  }) {
    final code = switch (error.code) {
      'internal' => 'internal',
      'data-loss' => 'data_loss',
      'unknown' => 'unknown',
      'invalid-argument' when operation == 'pull' => 'invalid_argument',
      'permission-denied' when operation == 'pull' => 'permission_denied',
      'failed-precondition' when operation == 'pull' => 'failed_precondition',
      _ => null,
    };
    if (code != null) {
      _reportFailure(session, 'sync_${operation}_$code', error, stack);
    }
  }

  void _reportInvalidDocument(_Session session) => _reportFailure(
    session,
    'sync_remote_document_invalid',
    StateError('Invalid training document'),
    StackTrace.current,
  );

  void _reportFailure(
    _Session session,
    String reason,
    Object error,
    StackTrace stack,
  ) {
    if (!_isCurrent(session)) return;
    unawaited(
      CrashlyticsService.recordHandledError(
        error,
        stack,
        reason: reason,
        oncePerProcess: true,
      ),
    );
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

enum _DeletionConfirmation { unconfirmed, invalidDocument, confirmed }

final class _Session {
  _Session({required this.uid, required this.pulls});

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
