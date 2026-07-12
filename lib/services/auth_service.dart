import 'package:firebase_auth/firebase_auth.dart';

// ── Firebase Auth wrapper (replaces in-memory _AuthStore)
class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// Returns null on success, human-readable error on failure.
  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyError(e.code);
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyError(e.code);
    }
  }

  Future<String?> resetPassword(String newPassword) async {
    try {
      await _auth.currentUser!.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return _friendlyError(e.code);
    }
  }

  Future<void> logout() => _auth.signOut();

  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':    return 'Account already exists. Please sign in.';
      case 'user-not-found':          return 'No account found. Please sign up first.';
      case 'wrong-password':          return 'Incorrect password. Please try again.';
      case 'invalid-email':           return 'Enter a valid email address.';
      case 'weak-password':           return 'Password is too weak (min 6 characters).';
      case 'requires-recent-login':   return 'Please log out and log in again before changing your password.';
      case 'invalid-credential':      return 'Incorrect email or password.';
      default:                        return 'Something went wrong ($code). Please try again.';
    }
  }
}
