/// A ready account and a side-effect-free check for work that finishes late.
final class SyncSession {
  const SyncSession(this.uid, this._isCurrent);

  final String uid;
  final bool Function() _isCurrent;

  bool get isCurrent => _isCurrent();
}

enum RestoreResult { complete, partial, rejected }

/// The data operations supplied by a feature for one ready account session.
abstract interface class FeatureSync {
  /// Signals committed local work. [sendNext] reads the current data.
  Stream<void> get pendingChanges;

  /// Processes one pending item. Returns false when the queue is empty.
  ///
  /// Bound external waits and throw on errors that need another attempt.
  Future<bool> sendNext();

  /// Reports a final result for the session or throws to retry later.
  ///
  /// A partial result terminates the attempt after valid data has been stored.
  Future<RestoreResult> restore();
}
