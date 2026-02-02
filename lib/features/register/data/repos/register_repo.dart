import 'package:firebase_auth/firebase_auth.dart';

abstract class RegisterRepository {
  Future<UserCredential> registerWithEmailAndPassword(String email, String password, String name);
}

class RegisterRepositoryImpl implements RegisterRepository {
  final FirebaseAuth _auth;

  RegisterRepositoryImpl(this._auth);

  @override
  Future<UserCredential> registerWithEmailAndPassword(String email, String password, String name) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await credential.user?.updateDisplayName(name);
    return credential;
  }
}
