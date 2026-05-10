import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool sendInstructions = false;
  bool isSubmitting = false;
  bool emailSubmitted = false;

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (!autoGeneratePassword && passwordController.text.trim().isEmpty) {
      return false;
    }
    return true;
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
    nameController.addListener(() => setState(() {}));
    passwordController.addListener(() => setState(() {}));
  }

  Future<void> submitStudent() async {
    setState(() => emailSubmitted = true);
    if (!formKey.currentState!.validate()) return;
    setState(() => isSubmitting = true);
    try {
      var newStudent = await GetIt.I<StudentService>().addStudent(
        nameController.text.trim(),
        emailController.text.trim(),
        autoGeneratePassword,
        autoGeneratePassword ? null : passwordController.text.trim(),
        sendInstructions,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student',
        parameters: {
          'status': 'success',
          'auto_generated_password': autoGeneratePassword.toString(),
          'sent_instructions': sendInstructions.toString(),
        },
      );

      if (!mounted) return;
      context.read<StudentCubit>().addStudent(newStudent);

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Student added successfully",
        onComplete: (_) {
          if (mounted) Navigator.pop(context);
        },
      );
    } on EmailAlreadyExist {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student',
        parameters: {'status': 'failed', 'error': 'student_exists'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "E-mail is already used",
          onComplete: (_) {},
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student',
        parameters: {'status': 'failed', 'error': "unknown_error"},
      );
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
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(
                                Icons.arrow_back,
                                size: 24,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'New Student',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ThemedInputField(
                          controller: nameController,
                          labelText: "Name",
                          textInputAction: TextInputAction.next,
                          hintText: "Ahmed Elbelehy",
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          controller: emailController,
                          obscureText: false,
                          labelText: "E-mail",
                          textInputAction: TextInputAction.next,
                          hintText: "ahmedElbelehy@twoaxis.org",
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        const SizedBox(height: 20),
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
                          ThemedInputField(
                            controller: passwordController,
                            labelText: "Password",
                            textInputAction: TextInputAction.done,
                            hintText: "•••••••••••••••••",
                          ),
                          const SizedBox(height: 10),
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
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant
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
                ),
                PrimaryButton(
                  text: isSubmitting ? "Adding..." : "Add Student",
                  onPressed: submitStudent,
                  enabled: !isSubmitting && isFormValid,
                ),
                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
