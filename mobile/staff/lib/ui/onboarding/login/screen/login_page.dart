import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/auth_service.dart';
import 'package:yaspo_staff/abstract/notification_service.dart';
import 'package:yaspo_staff/abstract/token_storage_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/user_type.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/app.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/ui/onboarding/login/widgets/input_field.dart';
import 'package:yaspo_staff/util/auth_validators.dart';
import 'package:yaspo_staff/ui/common/exception_container.dart';
import 'package:yaspo_staff/ui/onboarding/login/widgets/tenant_error_widget.dart';
import 'package:yaspo_staff/util/token_util.dart';
import 'package:yaspo_staff/values/spaces.dart';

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
      final response = await GetIt.I<AuthService>().login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      var userData = TokenUtil.decodeToken(response.accessToken);

      await GetIt.I<TokenStorageService>().setTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      if (mounted) {
        context.read<UserCubit>().setUserModel(userData);
      }

      final tenant = userData.tenant;
      final userType = userData.type;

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
            MaterialPageRoute(
              builder: (context) {
                if (userType == UserType.STAFF) {
                  return App();
                } else {
                  return Scaffold(
                    body: Center(child: Text('Students Home Page')),
                  );
                }
              },
            ),
          );

          final tenant = userData.tenant;

        if (tenant == null && mounted) {
          showDialog(
            context: context,
            builder: (_) => const TenantErrorDialog(),
          );
          return;
        }
        final notificationService = GetIt.I<NotificationService>();
        final hasPermission = await notificationService.hasPermission();

        if (!mounted) return;

        if (hasPermission) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const App()),
            (_) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const NotificationScreen()),
            (_) => false,
          );
        }
      }
    } on InvalidCredentialException {
      setState(() {
        errorException = 'Invalid email or password.';
      });
    } catch (e) {
      setState(() {
        errorException = 'Something went wrong, try again.';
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
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(fullscreenSpacing),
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
                  testKey: "email",
                  textInputAction: TextInputAction.next,
                  validator: (input) =>
                      AuthValidators.emailValidators(input, emailSubmitted),
                ),
                SizedBox(height: 10),
                InputField(
                  isPasswordField: true,
                  controller: passwordController,
                  labelText: 'Password:',
                  testKey: "password",
                  textInputAction: TextInputAction.done,
                  hintText: '•••••••••••',
                  validator: (input) => AuthValidators.passwordValidators(
                    input,
                    passwordSubmitted,
                  ),
                ),
                SizedBox(height: 20),
                errorException != null
                    ? ExceptionContainer(loginException: errorException!)
                    : Container(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              text: loading ? 'Loading...' : 'Log In',
              enabled: !loading,
              onPressed: login,
              testKey: "login_button",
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
          ],
        ),
      ),
    );
  }
}
