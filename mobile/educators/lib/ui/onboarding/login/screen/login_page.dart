import 'dart:developer';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yaspo_educators/model/auth_response_model.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/exception_container.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/input_field.dart';
import 'package:yaspo_educators/ui/common/input/primary_button.dart';
import 'package:yaspo_educators/services/auth_service.dart';
import 'package:yaspo_educators/ui/common/loading/loading_dialog.dart';
import 'package:yaspo_educators/util/auth_validators.dart';
import 'package:yaspo_educators/util/decoded_token.dart';
import 'package:yaspo_educators/values/spaces.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool emailSubmitted = false;
  bool passwordSubmitted = false;
  bool showLoginException = false;
  String loginException = '';

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    showLoadingDialog(context);
    try {
      AuthResponseModel authResponseModel = await AuthService.loginService(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      String accessToken = authResponseModel.accessToken;
      String refreshToken = authResponseModel.refreshToken;

      log(refreshToken);

      if (accessToken.isNotEmpty) {
        saveAccessToken(accessToken);
      } else {
        authResponseModel = await AuthService.refreshTokenService(refreshToken);
        accessToken = authResponseModel.accessToken;
        refreshToken = authResponseModel.refreshToken;
      }

      final userType = getUserTypeFromToken(accessToken);

      if (await userType != 'STAFF') {
        throw 'Only staff members are allowed to log in this app.';
        // !!! Log Out !!!
      }

      final tenant = getTenantFromToken(accessToken);

      if (await tenant == null || await tenant == {}) {
        const url = 'https://app.yaspo.twoaxis.org/';
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
        }
        throw 'Tenant is missing or empty.';
      }

      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (builder)=> ??? ));
    } catch (e) {
      log(e.toString());

      setState(() {
        showLoginException = true;
        loginException = e.toString();
      });

      if (showLoginException) {
        Future.delayed(Duration(milliseconds: 4500), () {
          setState(() {
            showLoginException = false;
          });
        });
      }
    } finally {
      if (mounted) {
        dismissLoadingDialog(context);
      }
    }
  }

  @override
  initState() {
    super.initState();

    emailController.addListener(() {
      if (emailSubmitted) {
        setState(() => emailSubmitted = false);
        formKey.currentState?.validate();
      }
    });
    passwordController.addListener(() {
      if (passwordSubmitted) {
        setState(() => passwordSubmitted = false);
        formKey.currentState?.validate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 80),
              Image.asset(
                'assets/images/yaspo_logo.png',
                width: 103,
                height: 56,
              ),
              SizedBox(height: 41),
              Text(
                'Get back to learning!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: colorScheme.onPrimary,
                ),
              ),
              SizedBox(height: 48),
              InputField(
                controller: emailController,
                labelText: 'E-mail:',
                hintText: 'somename@example.edu.eg',
                validator: (input) =>
                    AuthValidators.emailValidators(input, emailSubmitted),
              ),
              SizedBox(height: 10),
              InputField(
                isPasswordField: true,
                controller: passwordController,
                labelText: 'Password:',
                hintText: '•••••••••••',
                validator: (input) =>
                    AuthValidators.passwordValidators(input, passwordSubmitted),
              ),
              SizedBox(height: 20),
              ExceptionContainer(
                showLoginException: showLoginException,
                loginException: loginException,
              ),
              Spacer(),
              PrimaryButton(
                text: 'Log In',
                onPressed: () {
                  setState(() {
                    emailSubmitted = passwordSubmitted = true;
                  });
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
                      text: 'Terms of\nService',
                      style: TextStyle(decoration: TextDecoration.underline),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy.',
                      style: TextStyle(decoration: TextDecoration.underline),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
