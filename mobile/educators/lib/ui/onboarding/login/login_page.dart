import 'dart:developer';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/common/input/input_field.dart';
import 'package:yaspo_educators/ui/common/input/primary_button.dart';
import 'package:yaspo_educators/services/auth_service.dart';
import 'package:yaspo_educators/ui/common/loading/loading_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService authService = AuthService();

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    showLoadingDialog(context);
    try {
      final user = await authService.signInWithEmail(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (user != null) {
        log('Logged in as: ${user.email}');
        if (!mounted) return;
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (builder)=>???));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
      if (e.toString().contains('tenant')) {
        const url = 'https://app.yaspo.twoaxis.org/';
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
        }
      }
    } finally {
      if (mounted) {
        dismissLoadingDialog(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 100),
                Image.asset('assets/images/logo.png', scale: 1.7),
                SizedBox(height: 50),
                Text(
                  'Get back to learning!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 50),
                InputField(
                  controller: emailController,
                  labelText: 'E-mail:',
                  hintText: 'somename@example.edu.eg',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an email address';
                    }
                    final bool emailValid = RegExp(
                      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                    ).hasMatch(value);
                    if (!emailValid) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10),
                InputField(
                  isPasswordField: true,
                  controller: passwordController,
                  labelText: 'Password:',
                  hintText: '•••••••••••',
                  validator: (input) {
                    if (input == "" || input == null) {
                      return "Password is Required";
                    } else if (input.length < 8) {
                      return "password must be at least 8 chars";
                    } else {
                      return null;
                    }
                  },
                ),
                Spacer(),
                PrimaryButton(
                  text: 'Log In',
                  onPressed: () {
                    login();
                  },
                ),
                SizedBox(height: 20),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      TextSpan(text: 'By logging, you are agreeing to our '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(decoration: TextDecoration.underline),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
