import 'package:firebase_auth/firebase_auth.dart';

abstract class SignOutRepository {
  Future<void> signOut();
}

class SignOutRepositoryImpl implements SignOutRepository {
  final FirebaseAuth _auth;

  SignOutRepositoryImpl(this._auth);

  @override
  Future<void> signOut() {
    return _auth.signOut();
  }
}
