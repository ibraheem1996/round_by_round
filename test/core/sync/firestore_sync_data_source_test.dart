import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:round_by_round/core/sync/firestore_sync_data_source.dart';

void main() {
  test('Firestore failure retains its code and the provider stack', () async {
    final providerStack = StackTrace.fromString('original Firestore stack');
    final source = FirestoreSyncDataSource(_Firestore(providerStack));

    await source
        .pullDocuments('account', 'customExercises', null)
        .then<void>(
          (_) => fail('Expected the Firestore operation to fail'),
          onError: (Object error, StackTrace stack) {
            expect(
              error,
              isA<FirestoreSyncFailure>().having(
                (failure) => failure.code,
                'error code',
                'data-loss',
              ),
            );
            expect(stack.toString(), providerStack.toString());
          },
        );
  });
}

final class _Firestore extends Fake implements FirebaseFirestore {
  _Firestore(this.stack);

  final StackTrace stack;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    Error.throwWithStackTrace(
      FirebaseException(plugin: 'cloud_firestore', code: 'data-loss'),
      stack,
    );
  }
}
