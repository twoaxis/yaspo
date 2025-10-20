import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:yaspo_educators/core/api_network.dart';
import 'package:yaspo_educators/cubit/user/user_cubit.dart';
import 'package:yaspo_educators/enums/user_type.dart';
import 'package:yaspo_educators/exceptions/auth_exception.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/services/auth_service.dart';
import 'package:yaspo_educators/ui/common/input/primary_button.dart';
import 'package:yaspo_educators/util/auth_validators.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/exception_container.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/input_field.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/tenant_error_widget.dart';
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
  String? errorException;
  bool loading = false;

  Future<void> login() async {
    setState(() {
      emailSubmitted = true;
      passwordSubmitted = true;
      errorException = null;
    });
    if (!formKey.currentState!.validate()) return;
    setState(() {
      loading = true;
    });

    try {
      final response = await AuthService(apiClient: ApiClient()).login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final tokenBox = await Hive.openBox('token');

      var userData = TokenUtil.decodeToken(response.accessToken);

      if (userData.type != UserType.STAFF) {
        await tokenBox.delete('access_token');
        await tokenBox.delete('refresh_token');

        setState(() {
          errorException = "This app is for staff only.";
        });
      } else {
        await tokenBox.put('access_token', response.accessToken);
        await tokenBox.put('refresh_token', response.refreshToken);
        if (mounted) {
          context.read<UserCubit>().setUserModel(userData);
          print("the data $userData");
        }

        final tenant = userData.tenant;

        if (tenant == null) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (BuildContext context) => const TenantErrorDialog(),
            );
          }
        } else {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => App()),
            );
          }
        }
      }
    } on InvalidCredentialException {
      setState(() {
        errorException = 'Invalid email or password.';
      });
    } catch (e) {
      setState(() {
        errorException = 'Something went wrong,try again.';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  initState() {
    super.initState();

    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }

      if (errorException != null) {
        setState(() => errorException = null);
      }
    });
    passwordController.addListener(() {
      if (passwordSubmitted) {
        passwordSubmitted = false;
        formKey.currentState?.validate();
      }

      if (errorException != null) {
        setState(() => errorException = null);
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
                textInputAction: TextInputAction.next,
                validator: (input) =>
                    AuthValidators.emailValidators(input, emailSubmitted),
              ),
              SizedBox(height: 10),
              InputField(
                isPasswordField: true,
                controller: passwordController,
                labelText: 'Password:',
                textInputAction: TextInputAction.done,
                hintText: '•••••••••••',
                validator: (input) =>
                    AuthValidators.passwordValidators(input, passwordSubmitted),
              ),
              SizedBox(height: 20),
              errorException != null
                  ? ExceptionContainer(loginException: errorException!)
                  : Container(),
              Spacer(),
              PrimaryButton(
                text: loading ? 'Loading...' : 'Log In',
                enabled: !loading,
                onPressed: login,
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
