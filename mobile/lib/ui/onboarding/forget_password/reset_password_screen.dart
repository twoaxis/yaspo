import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool passwordSubmitted = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    passwordController.addListener(_onFieldChanged);
    confirmPasswordController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (passwordSubmitted) {
      if (mounted) {
        setState(() {
          passwordSubmitted = false;
        });
        formKey.currentState?.validate();
      }
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> resetPassword() async {
    setState(() {
      passwordSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Passwords do not match",
          onComplete: (_) {},
        );
      }
      return;
    }

    setState(() => loading = true);

    try {
      await GetIt.I<AuthService>().resetPasswordSubmit(
        widget.email,
        widget.otp,
        passwordController.text.trim(),
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'reset_password_submit',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 4),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Password reset successful! Please login with your new password.",
          onComplete: (_) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'reset_password_submit',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Something went wrong. Please try again.",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                        const SizedBox(height: 20),
                        Image.asset(
                          'assets/images/yaspo_logo.png',
                          width: 103,
                          height: 56,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Set New Password',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Please enter your new password below.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        ThemedInputField(
                          controller: passwordController,
                          labelText: 'New Password',
                          hintText: '•••••••••••',
                          obscureText: true,
                          toggleVisibilityButton: true,
                          primaryColored: true,
                          textInputAction: TextInputAction.next,
                          validator: (input) => validatePassword(
                            input,
                            isSubmitted: passwordSubmitted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ThemedInputField(
                          controller: confirmPasswordController,
                          labelText: 'Confirm Password',
                          hintText: '•••••••••••',
                          obscureText: true,
                          toggleVisibilityButton: true,
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          validator: (input) {
                            if (passwordSubmitted) {
                              if (input == null || input.isEmpty) {
                                return "Please confirm your password";
                              }
                              if (input != passwordController.text) {
                                return "Passwords do not match";
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: loading ? "Resetting..." : "Reset Password",
                enabled: !loading,
                onPressed: resetPassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
