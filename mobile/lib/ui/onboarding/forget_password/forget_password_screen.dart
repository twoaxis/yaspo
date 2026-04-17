import 'package:flutter/material.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/verify_otp_screen.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController emailController = TextEditingController();
  bool emailSubmitted = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(() {
      if (emailSubmitted) {
        setState(() {
          emailSubmitted = false;
        });
        formKey.currentState?.validate();
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> requestPasswordReset() async {
    setState(() {
      emailSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await GetIt.I<AuthService>().resetPassword(emailController.text.trim());

      await GetIt.I<AnalyticsService>().trackEvent(
        'request_password_reset',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 4),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Verification link sent to your email",
          onComplete: (_) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    VerifyOtpScreen(email: emailController.text.trim()),
              ),
            );
          },
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'request_password_reset',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Failed to send reset link. Please try again.",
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
                          'Forgot Password?',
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
                            'Enter your email address and we\'ll send you a link to reset your password.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        ThemedInputField(
                          controller: emailController,
                          labelText: 'E-mail',
                          hintText: 'somename@example.edu.eg',
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: loading ? "Sending..." : "Send Reset Link",
                enabled: !loading,
                onPressed: requestPasswordReset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
