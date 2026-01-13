import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/notification/notification_screen.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool emailSubmitted = false;
  bool passwordSubmitted = false;
  bool loading = false;

  Future<void> login() async {
    setState(() {
      emailSubmitted = true;
      passwordSubmitted = true;
    });
    if (!formKey.currentState!.validate()) return;
    setState(() {
      loading = true;
    });

    try {
      String? fcmToken = await GetIt.I<NotificationService>().getFcmToken();
      var response = await GetIt.I<AuthService>().login(
        emailController.text.trim(),
        passwordController.text.trim(),
        fcmToken!,
      );

      var userData = TokenUtil.decodeToken(response.accessToken);

      await GetIt.I<TokenStorageService>().setTokens(
        response.accessToken,
        response.refreshToken,
      );

      if (mounted) {
        context.read<UserCubit>().setUserModel(userData);
      }

      var tenant = userData.tenant;
      var userType = userData.type;
      var notificationService = GetIt.I<NotificationService>();
      var hasPermission = await notificationService.hasPermission();

      if (tenant == null) {
        if (mounted) {
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: colorScheme.primary,
            text: "You haven't finished creating your tenant",
            onComplete: (_) {},
          );
        }
      } else {
        if (mounted) {
          if (hasPermission) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) {
                  if (userType == UserType.STAFF) {
                    return const StaffAppHost();
                  } else {
                    return const Scaffold(
                      body: Center(child: Text('Students Home Page')),
                    );
                  }
                },
              ),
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
      }
    } on InvalidCredentialException {
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: colorScheme.primary,
          text: "Invalid E-mail or Password",
          onComplete: (_) {},
        );
      }
    } catch (e) {
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: colorScheme.primary,
          text: "An error has occurred",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
    });
    passwordController.addListener(() {
      if (passwordSubmitted) {
        passwordSubmitted = false;
        formKey.currentState?.validate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Image.asset(
                          'assets/images/yaspo_logo.png',
                          width: 103,
                          height: 56,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Get back to learning!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 48),
                        ThemedInputField(
                          controller: emailController,
                          labelText: 'E-mail',
                          hintText: 'somename@example.edu.eg',
                          primaryColored: true,
                          testKey: "email",
                          textInputAction: TextInputAction.next,
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        const SizedBox(height: 10),
                        ThemedInputField(
                          obscureText: true,
                          toggleVisibilityButton: true,
                          controller: passwordController,
                          labelText: 'Password',
                          testKey: "password",
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          hintText: '•••••••••••',
                          validator: (input) => validatePassword(
                            input,
                            isSubmitted: passwordSubmitted,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: "Login",
                  enabled: !loading,
                  onPressed: login,
                  testKey: "login_button",
                ),
                const SizedBox(height: 20),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    children: [
                      const TextSpan(
                        text: 'By logging, you are agreeing to our ',
                      ),
                      TextSpan(
                        text: 'Terms of\nService',
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy.',
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
