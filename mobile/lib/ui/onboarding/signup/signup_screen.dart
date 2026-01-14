import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool emailSubmitted = false;
  bool passwordSubmitted = false;
  bool nameSubmitted = false;
  bool confirmPasswordSubmitted = false;
  bool loading = false;

  Future<void> signup() async {
    setState(() {
      nameSubmitted = true;
      emailSubmitted = true;
      passwordSubmitted = true;
      confirmPasswordSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;
    setState(() {
      loading = true;
    });

    try {
      String? fcmToken = await GetIt.I<NotificationService>().getFcmToken();
      var response = await GetIt.I<AuthService>().signup(
        nameController.text.trim(),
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

      // Navigate to create tenant screen
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.check_circle_outline_outlined,
          iconColor: colorScheme.tertiary,
          text: "create user successfully",
          onComplete: (_) {},
        );
      }
    } on UserExistException {
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: colorScheme.primary,
          text: "User already exist",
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
    nameController.addListener(() {
      if (nameSubmitted) {
        nameSubmitted = false;
        formKey.currentState?.validate();
      }
    });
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
    confirmPasswordController.addListener(() {
      if (confirmPasswordSubmitted) {
        confirmPasswordSubmitted = false;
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
                          'Create an account',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 48),
                        ThemedInputField(
                          controller: nameController,
                          labelText: 'Full Name:',
                          hintText: 'John Smith',
                          primaryColored: true,
                          testKey: "name",
                          textInputAction: TextInputAction.next,
                          validator: (input) =>
                              validateName(input, isSubmitted: nameSubmitted),
                        ),
                        const SizedBox(height: 10),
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
                          textInputAction: TextInputAction.next,
                          hintText: '•••••••••••',
                          validator: (input) => validatePassword(
                            input,
                            isSubmitted: passwordSubmitted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ThemedInputField(
                          obscureText: true,
                          toggleVisibilityButton: true,
                          controller: confirmPasswordController,
                          labelText: 'Confirm Password',
                          testKey: "confirm_password",
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          hintText: '•••••••••••',
                          validator: (input) => validateConfirmPassword(
                            input,
                            passwordController.text,
                            isSubmitted: confirmPasswordSubmitted,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: "Create Account",
                  enabled: !loading,
                  onPressed: signup,
                  testKey: "signup_button",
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
