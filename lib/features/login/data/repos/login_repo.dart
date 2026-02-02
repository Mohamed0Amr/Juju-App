import 'package:firebase_auth/firebase_auth.dart';

abstract class LoginRepository {
  Future<UserCredential> loginWithEmailAndPassword(String email, String password);
}

class LoginRepositoryImpl implements LoginRepository {
  final FirebaseAuth _auth;

  LoginRepositoryImpl(this._auth);

  @override
  Future<UserCredential> loginWithEmailAndPassword(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }
}
