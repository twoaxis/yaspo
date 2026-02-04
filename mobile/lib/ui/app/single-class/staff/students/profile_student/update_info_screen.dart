import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateStudentScreen extends StatefulWidget {
  final Student student;

  const UpdateStudentScreen({
    super.key,
    required this.student,
  });

  @override
  State<UpdateStudentScreen> createState() => _UpdateStudentScreenState();
}

class _UpdateStudentScreenState extends State<UpdateStudentScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;

  bool isSubmitting = false;
  bool emailSubmitted = false;
  bool nameSubmitted = false;

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    return true;
  }

  bool get hasDataChanged {
    return nameController.text.trim() != widget.student.name ||
        emailController.text.trim() != widget.student.email;
  }


  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.student.name);
    emailController = TextEditingController(text: widget.student.email);

    nameController.addListener(() => setState(() {}));
    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
      setState(() {});
    });
  }

  Future<void> updateStudent() async {
    setState(() {
      emailSubmitted = true;
      nameSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      await GetIt.I<StudentService>().updateStudentInfo(
        widget.student.id,
        nameController.text.trim(),
        emailController.text.trim(),
      );

      if (!mounted) return;

      context.read<StudentCubit>().updateStudent(
        Student(
          id: widget.student.id,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          createdAt: widget.student.createdAt,
        ),
      );

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Student updated successfully",
        onComplete: (_) => Navigator.pop(context),
      );
    } on EmailAlreadyExist {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "E-mail is already used",
        onComplete: (_) {},
      );
    } catch (_) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "An error has occurred",
        onComplete: (_) {},
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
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
                  const SizedBox(width: 10),
                  Text(
                    widget.student.name,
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
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      ThemedInputField(
                        controller: nameController,
                        labelText: "Name",
                        hintText: "Ahmed Helmy",
                        textInputAction: TextInputAction.next,
                        validator: (input) =>
                            validateName(input, isSubmitted: nameSubmitted),
                      ),
                      const SizedBox(height: 31),
                      ThemedInputField(
                        controller: emailController,
                        labelText: "Email",
                        hintText: "ahmedhelmy@twoaxis.org",
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: (input) =>
                            validateEmail(input, isSubmitted: emailSubmitted),
                      ),
                    ],
                  ),
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? "Updating..." : "Update Info",
                onPressed: isFormValid && hasDataChanged && !isSubmitting
                    ? updateStudent
                    : null,
                enabled: isFormValid && hasDataChanged && !isSubmitting,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
