import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/reset_password_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController otpController = TextEditingController();
  bool otpSubmitted = false;
  bool loading = false;
  String instructionText = "";

  @override
  void initState() {
    super.initState();
    instructionText =
        'Please enter the verification code sent to ${widget.email}';
    otpController.addListener(() {
      if (otpSubmitted) {
        setState(() {
          otpSubmitted = false;
        });
        formKey.currentState?.validate();
      }
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  Future<void> verifyOtp() async {
    setState(() {
      otpSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      await Future.wait([
        if (mounted)
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 2),
            icon: Icons.sync,
            iconColor: Theme.of(context).colorScheme.primary,
            text: "Verifying code...",
            onComplete: (_) {},
          ),
        GetIt.I<AuthService>().resetPasswordVerify(
          widget.email,
          otpController.text.trim(),
        ),
      ]);

      await GetIt.I<AnalyticsService>().trackEvent(
        'verify_otp',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(
              email: widget.email,
              otp: otpController.text.trim(),
            ),
          ),
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'verify_otp',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        setState(() {
          otpController.clear();
          instructionText = "Enter new code";
        });

        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Invalid code. Sending a new one...",
          onComplete: (_) async {
            try {
              await GetIt.I<AuthService>().resetPassword(widget.email);
            } catch (e) {
              if (mounted) {
                showTimedModalNotice(
                  context: context,
                  duration: const Duration(seconds: 3),
                  icon: Icons.error_outline,
                  iconColor: Theme.of(context).colorScheme.error,
                  text: "Failed to resend code. Please try again later.",
                  onComplete: (_) {},
                );
              }
            }
          },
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
                          'Enter OTP',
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
                            instructionText,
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
                          controller: otpController,
                          labelText: 'OTP Code',
                          hintText: '123456',
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          validator: (input) {
                            if (otpSubmitted) {
                              if (input == null || input.isEmpty) {
                                return "Please enter the OTP";
                              }
                              if (input.length < 4) {
                                return "OTP is too short";
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: loading ? "Verifying..." : "Verify Code",
                enabled: !loading,
                onPressed: verifyOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
