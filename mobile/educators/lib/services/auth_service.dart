//import 'package:firebase_auth/firebase_auth.dart';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

Dio dio = Dio();

class AuthService {
  // final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream<User?> get userChanges => _auth.userChanges();

  // Future<User?> signInWithEmail(String email, String password) async {
  //   try {
  //     final credential = await _auth.signInWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );

  //     final user = credential.user;
  //     if (user == null) return null;

  //     final idTokenResult = await user.getIdTokenResult(true);
  //     final claims = idTokenResult.claims ?? {};

  //     if (claims['type'] != 'educator') {
  //       await signOut();
  //       throw 'You don\'t have access.';
  //     }

  //     if (claims['tenant'] == null || claims['tenant'].toString().isEmpty) {
  //       await signOut();
  //       throw 'Finish creating your tenant on our web application';
  //     }

  //     return user;
  //   } on FirebaseAuthException catch (e) {
  //     switch (e.code) {
  //       case 'invalid-email':
  //         throw 'Please enter a valid email address.';
  //       case 'user-not-found':
  //         throw 'No account found for this email.';
  //       case 'wrong-password':
  //         throw 'Incorrect password. Please try again.';
  //       case 'invalid-credential':
  //         throw 'Your login session has expired. Please sign in again.';
  //       default:
  //         throw 'An unexpected error occurred. Please try again.';
  //     }
  //   }
  // }

  // Future<void> signOut() async {
  //   await _auth.signOut();
  // }

 static Future login(String email, String password) async {
    try {
      Response response = await dio.post(
        'https://api.yaspo.twoaxis.org/auth/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Unexpected error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw 'Invalid or missing fields.';
      } else if (e.response?.statusCode == 401) {
        throw 'Invalid email or password.';
      } else {
        throw 'Login failed. Please try again.';
      }
    }
  }
}
