
import 'package:firebase_auth/firebase_auth.dart';

import '../contract/services.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _injected = auth;

  final FirebaseAuth? _injected;

  FirebaseAuth get _auth => _injected ?? FirebaseAuth.instance;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
        'Firebase Error [${e.code}]: ${e.message}',
      );
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
        'Firebase Error [${e.code}]: ${e.message}',
      );
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
