import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_screen.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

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

      await GetIt.I<CredentialManagerService>().saveCredentials(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      await GetIt.I<AnalyticsService>().identifyUser(userData.id, 'staff');
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_signup',
        parameters: {'status': 'success', 'type': 'staff'},
      );
      if (mounted) {
        context.read<UserCubit>().setUserModel(userData);
      }
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => TenantScreen()),
        );
      }
    } on UserExistException {
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_signup',
        parameters: {'status': 'failed', 'error': 'user_exists'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "User already exist",
          onComplete: (_) {},
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_signup',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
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
                        Align(
                          alignment: Alignment.topLeft,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_outlined,
                              size: 25,
                            ),
                          ),
                        ),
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
                            color: Theme.of(context).colorScheme.onSurface,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}