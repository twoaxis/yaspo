import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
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
  bool sendInstructions = true;
  bool isSubmitting = false;
  String? emailErrorMessage;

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
    for (var controller in [
      nameController,
      emailController,
      passwordController,
    ]) {
      controller.addListener(() {
        if (emailErrorMessage != null) {
          setState(() => emailErrorMessage = null);
        }
        setState(() {});
      });
    }
  }

  Future<void> submitStudent() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      var newStudent = await GetIt.I<StudentService>().addStudent(
        nameController.text.trim(),
        emailController.text.trim(),
        autoGeneratePassword,
        autoGeneratePassword ? null : passwordController.text.trim(),
      );

      if (!mounted) return;
      context.read<StudentCubit>().addStudent(newStudent);

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: colorScheme.tertiary,
        text: "Students added successfully",
        onComplete: (_) {
          Navigator.pop(context);
        },
      );
    } on EmailAlreadyExist {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: colorScheme.primary,
        text: "E-mail is already used",
        onComplete: (_) {},
      );
    } catch (_) {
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
                                color: colorScheme.onPrimary,
                              ),
                            ),
                            Text(
                              'New Student',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimary,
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
                        ),
                        const SizedBox(height: 20),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: colorScheme.primary.withAlpha(204),
                          checkColor: colorScheme.surface,
                          title: Text(
                            "Autogenerate a password",
                            style: TextStyle(
                              color: colorScheme.onPrimary,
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
                          activeColor: colorScheme.primary.withAlpha(204),
                          checkColor: colorScheme.surface,
                          title: Text(
                            "Send user instructions on how to login.",
                            style: TextStyle(
                              color: autoGeneratePassword
                                  ? colorScheme.surfaceContainer.withAlpha(127)
                                  : colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                          value: sendInstructions,
                          onChanged: autoGeneratePassword
                              ? null
                              : (v) => setState(() => sendInstructions = v!),
                        ),
                        if (emailErrorMessage != null) ...[
                          const SizedBox(height: 10),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                emailErrorMessage!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: isSubmitting ? "Adding..." : "Add Student",
                  onPressed: submitStudent,
                  enabled: !isSubmitting && isFormValid,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
