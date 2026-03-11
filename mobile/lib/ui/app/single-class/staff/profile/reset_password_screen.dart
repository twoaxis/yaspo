import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ResetPasswordScreen extends StatefulWidget {
  final Student? student;
  final Staff? staff;
  final String classId;

  const ResetPasswordScreen({
    super.key,
    this.student,
    this.staff,
    this.classId = 'single',
  }) : assert(student != null || staff != null);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenUIState();
}

class _ResetPasswordScreenUIState extends State<ResetPasswordScreen> {
  final passwordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool sendInstructions = false;
  bool isSubmitting = false;

  bool get canSubmit {
    if (isSubmitting) return false;
    if (autoGeneratePassword) return true;
    return passwordController.text.trim().isNotEmpty;
  }

  Future<void> resetPassword() async {
    if (!canSubmit) return;

    setState(() => isSubmitting = true);

    try {
      if (widget.student != null) {
        await GetIt.I<StudentService>().resetStudentPassword(
          widget.student!.id,
          autoGeneratePassword,
          autoGeneratePassword ? null : passwordController.text.trim(),
          autoGeneratePassword ? null : sendInstructions,
        );
        GetIt.I<AnalyticsService>().trackEvent(
          'reset_password',
          parameters: {'type': 'student', 'status': 'success'},
        );
      } else {
        await GetIt.I<StaffService>().resetStaffPassword(
          widget.staff!.id,
          autoGeneratePassword,
          autoGeneratePassword ? null : passwordController.text.trim(),
          autoGeneratePassword ? null : sendInstructions,
        );
        GetIt.I<AnalyticsService>().trackEvent(
          'reset_password',
          parameters: {'type': 'staff', 'status': 'success'},
        );
      }

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Password reset successfully",
        onComplete: (_) => Navigator.pop(context),
      );
    } catch (_) {
      if (widget.student != null) {
        GetIt.I<AnalyticsService>().trackEvent(
          'reset_password',
          parameters: {'type': 'student', 'status': 'failed'},
        );
      } else {
        GetIt.I<AnalyticsService>().trackEvent(
          'reset_password',
          parameters: {'type': 'staff', 'status': 'failed'},
        );
      }
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "An error has occurred",
        onComplete: (_) {},
      );
    } catch (e) {
      if (mounted) {
        String msg = "An error has occurred";
        if (e is OfflineException) msg = e.message;

        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: msg,
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  void initState() {
    super.initState();
    passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      size: 25,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    widget.student?.name ?? widget.staff!.name,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).colorScheme.surface,
                      title: Text(
                        "Autogenerate a password",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                        ),
                      ),
                      value: autoGeneratePassword,
                      onChanged: (value) {
                        setState(() {
                          autoGeneratePassword = value!;
                          if (autoGeneratePassword) sendInstructions = true;
                        });
                      },
                    ),
                    if (!autoGeneratePassword) ...[
                      const SizedBox(height: 18.5),
                      ThemedInputField(
                        controller: passwordController,
                        labelText: "Password",
                        textInputAction: TextInputAction.done,
                        hintText: "•••••••••••••••••",
                      ),
                      const SizedBox(height: 20),
                    ],
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                      checkColor: Theme.of(context).colorScheme.surface,
                      title: Text(
                        "Send user instructions on how to login.",
                        style: TextStyle(
                          color: autoGeneratePassword
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                        ),
                      ),
                      value: sendInstructions,
                      onChanged: autoGeneratePassword
                          ? null
                          : (v) => setState(() => sendInstructions = v!),
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? "Resetting..." : "Reset Password",
                onPressed: canSubmit ? resetPassword : null,
                enabled: canSubmit,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
