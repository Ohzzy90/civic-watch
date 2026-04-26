import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print("Firebase Auth Error: ${e.code}");
      return null;
    } catch (e) {
      print("General Auth Error: $e");
      return null;
    }
  }

  Future<User?> logIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print("Firebase Login Error: ${e.code}");
      return null;
    } catch (e) {
      print("General Login Error: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print("Logout Error: $e");
    }
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get userStream => _auth.authStateChanges();
}