import 'package:firebase_auth/firebase_auth.dart';

/// Firestore data belongs to an anonymous Firebase user: one per installation, created on the
/// first launch and kept on the device by Firebase, so it survives restarts and works offline.
class AnonymousUser {
  AnonymousUser([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// The current user id, or null until the first sign-in succeeds.
  Stream<String?> get uidChanges => _auth.authStateChanges().map((user) => user?.uid);

  /// The user id, signing in first if needed. Throws [FirebaseAuthException] when the very first
  /// sign-in happens without internet.
  Future<String> uid() async => _auth.currentUser?.uid ?? (await _auth.signInAnonymously()).user!.uid;
}
