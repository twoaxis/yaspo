// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:yaspo_educators/services/auth_service.dart';
// import 'package:yaspo_educators/ui/common/loading/loading_dialog.dart';
// import 'package:yaspo_educators/util/decoded_token.dart';

// class LoginControllers {
//   LoginControllers({
//     required this.formKey,
//     required this.emailController,
//     required this.passwordController,
//   });

//   final GlobalKey<FormState> formKey;
//   final TextEditingController emailController;
//   final TextEditingController passwordController;

//   Future<void> login(BuildContext context) async {
//     if (!formKey.currentState!.validate()) return;
//     showLoadingDialog(context);
//     try {
//       await AuthService.loginService(
//         emailController.text.trim(),
//         passwordController.text.trim(),
//       );
//       final Map<String, dynamic>? accessTokens = await getDecodedAccessToken();
//       log(
//         'Logged in as: ${getUserNameFromToken(accessTokens!['access_token'])}',
//       );
//       // if (!mounted) return;
//       // Navigator.pushReplacement(context, MaterialPageRoute(builder: (builder)=> ??? ));
//     } catch (e) {
//       //  if (!mounted) return;

//       log(e.toString());

//       setState(() {
//         showLoginException = true;
//         loginException = e.toString();
//       });

//       if (showLoginException) {
//         Future.delayed(Duration(milliseconds: 4500), () {
//           setState(() {
//             showLoginException = false;
//           });
//         });
//       }

//       if (e.toString().contains('tenant')) {
//         const url = 'https://app.yaspo.twoaxis.org/';
//         if (await canLaunchUrl(Uri.parse(url))) {
//           await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//         }
//       }
//     } finally {
//       if (mounted) {
//         dismissLoadingDialog(context);
//       }
//     }
//   }
// }


import 'package:flutter/material.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}