import 'package:firebase_auth/firebase_auth.dart';

import 'token_storage.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TokenStorage _tokens = TokenStorage();

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<bool> isLoggedIn() async {
    final token = await _tokens.read();
    return token != null || _auth.currentUser != null;
  }

  String? get currentEmail => _auth.currentUser?.email;

  Future<void> logout() async {
    await _tokens.clear();
    await _auth.signOut();
  }
}