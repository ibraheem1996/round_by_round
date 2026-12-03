import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/app/sync/sync_coordinator.dart';
import 'package:round_by_round/core/sync/feature_sync.dart';

void main() {
  testWidgets('prioritizes local work but restores with a backlog', (
    tester,
  ) async {
    final operations = <String>[];
    var pending = 20;
    final feature = _Feature(
      send: () async {
        if (pending == 0) return false;
        pending--;
        operations.add('send');
        return true;
      },
      read: () async {
        operations.add('restore');
        return RestoreResult.partial;
      },
    );
    final sync = SyncCoordinator([
      (session) => feature,
    ], currentUserId: () => 'a');
    addTearDown(feature.changes.close);
    addTearDown(sync.stop);

    sync.setForeground(true);
    await tester.pump();
    expect(operations, isEmpty);
    sync.setAccount('a');
    await tester.pump();

    final restore = operations.indexOf('restore');
    expect(restore, inInclusiveRange(2, 19));
    expect(operations.where((operation) => operation == 'send'), hasLength(20));
    sync.setForeground(false);
    sync.setForeground(true);
    feature.changes.add(null);
    await tester.pump();
    expect(
      operations.where((operation) => operation == 'restore'),
      hasLength(1),
    );
  });

  testWidgets('send and restore defer independently across features', (
    tester,
  ) async {
    final operations = <String>[];
    var firstSends = 0;
    var secondReads = 0;
    var secondPending = false;
    final first = _Feature(
      send: () async {
        operations.add('send a');
        if (firstSends++ == 0) throw TimeoutException('send');
        return false;
      },
      read: () async {
        operations.add('restore a');
        return RestoreResult.complete;
      },
    );
    final second = _Feature(
      send: () async {
        if (!secondPending) return false;
        secondPending = false;
        operations.add('send b');
        return true;
      },
      read: () async {
        operations.add('restore b');
        if (secondReads++ == 0) throw TimeoutException('restore');
        return RestoreResult.complete;
      },
    );
    final sync = SyncCoordinator(
      [(session) => first, (session) => second],
      currentUserId: () => 'a',
      now: tester.binding.clock.now,
    );
    addTearDown(first.changes.close);
    addTearDown(second.changes.close);
    addTearDown(sync.stop);
    sync.setAccount('a');
    sync.setForeground(true);
    await tester.pump();

    expect(operations, ['send a', 'restore a', 'restore b']);
    secondPending = true;
    second.changes.add(null);
    first.changes.add(null);
    await tester.pump();
    expect(operations.last, 'send b');
    expect(firstSends, 1);
    expect(secondReads, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(operations.sublist(3), ['send b', 'send a', 'restore b']);
  });

  testWidgets('invalidates work on account changes and stops in background', (
    tester,
  ) async {
    final sessions = <SyncSession>[];
    final features = <_Feature>[];
    final reads = <String>[];
    final staleSend = Completer<bool>();
    var currentUser = 'a';
    final sync = SyncCoordinator([
      (session) {
        sessions.add(session);
        final feature = _Feature(
          send: features.isEmpty ? () => staleSend.future : () async => false,
          read: () async {
            reads.add(session.uid);
            return RestoreResult.complete;
          },
        );
        features.add(feature);
        addTearDown(feature.changes.close);
        return feature;
      },
    ], currentUserId: () => currentUser);
    sync.setAccount('a');
    sync.setForeground(true);
    await tester.pump();

    currentUser = 'b';
    expect(sessions.first.isCurrent, isFalse);
    sync.setAccount('b');
    currentUser = 'a';
    sync.setAccount('a');
    sync.setForeground(false);
    staleSend.completeError(TimeoutException('stale session'));
    await tester.pump();
    expect(reads, isEmpty);
    expect(sessions.map((session) => session.isCurrent), [false, false, true]);
    expect(features.map((feature) => feature.changes.hasListener), [
      false,
      false,
      true,
    ]);

    sync.setForeground(true);
    await tester.pump();
    expect(reads, ['a']);
    sync.stop();
    expect(sessions.last.isCurrent, isFalse);
    expect(features.last.changes.hasListener, isFalse);
  });
}

class _Feature implements FeatureSync {
  _Feature({required this.send, required this.read});

  final Future<bool> Function() send;
  final Future<RestoreResult> Function() read;
  final changes = StreamController<void>();

  @override
  Stream<void> get pendingChanges => changes.stream;

  @override
  Future<bool> sendNext() => send();

  @override
  Future<RestoreResult> restore() => read();
}
