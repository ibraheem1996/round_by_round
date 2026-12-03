enum SignInProvider { google, apple }

enum SignInResult {
  success,
  canceled,
  networkError,
  serviceUnavailable,
  accountConflict,
  failed,
}

abstract interface class AuthGateway {
  /// The current identity, including before a session change is delivered.
  String? get currentUserId;

  /// Emits the restored session first, followed by changes to the signed-in UID.
  Stream<String?> watchUserId();

  /// Reports the provider request outcome. The session stream confirms access.
  Future<SignInResult> signIn(SignInProvider provider);
}
