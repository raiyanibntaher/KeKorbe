import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static Future<UserCredential?> checkCredentials(
    String email,
    String password,
  ) async {
    try {
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      return null;
    }
  }
}
