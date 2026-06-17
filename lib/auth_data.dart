import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthenticationSource {
  Future<void> register(String email, String password);
}

class AuthenticationRemote extends AuthenticationSource {
  @override
  Future<void> register(String email, String password) async {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(), password: password.trim());
  }
}
