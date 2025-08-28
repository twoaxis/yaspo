import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get userChanges => _auth.userChanges();

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) return null;

      final idTokenResult = await user.getIdTokenResult(true);
      final claims = idTokenResult.claims ?? {};

      if (claims['type'] != 'educator') {
        await signOut();
        throw 'You don\'t have access.';
      }

      if (claims['tenant'] == null || claims['tenant'].toString().isEmpty) {
        await signOut();
        throw 'Finish creating your tenant on our web application';
      }

      return user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw 'Please enter a valid email address.';
        case 'user-not-found':
          throw 'No account found for this email.';
        case 'wrong-password':
          throw 'Incorrect password. Please try again.';
        case 'invalid-credential':
          throw 'Your login session has expired. Please sign in again.';
        default:
          throw 'An unexpected error occurred. Please try again.';
      }
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
