import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;

  bool isSubmitting = false;
  bool emailSubmitted = false;
  bool nameSubmitted = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.user.name);
    emailController = TextEditingController(text: widget.user.email);

    nameController.addListener(() => setState(() {}));
    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
      setState(() {});
    });
  }

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    return true;
  }

  bool get hasDataChanged {
    return nameController.text.trim() != widget.user.name ||
        emailController.text.trim() != widget.user.email;
  }

  Future<void> updateProfile() async {
    setState(() {
      emailSubmitted = true;
      nameSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      if (widget.user.type == UserType.STUDENT) {
        await GetIt.I<StudentService>().updateStudentInfo(
          widget.user.id,
          nameController.text.trim(),
          emailController.text.trim(),
        );
      } else {
        await GetIt.I<StaffService>().updateStaff(
          widget.user.id,
          name:
              nameController.text.trim() != widget.user.name
                  ? nameController.text.trim()
                  : null,
          email:
              emailController.text.trim() != widget.user.email
                  ? emailController.text.trim()
                  : null,
        );
      }

      if (!mounted) return;

      var updatedUser = User(
        tenant: widget.user.tenant,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        type: widget.user.type,
        id: widget.user.id,
        permissions: widget.user.permissions,
      );

      context.read<UserCubit>().setUserModel(updatedUser);

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Profile updated successfully",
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
                    "Edit Profile",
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
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ThemedInputField(
                          controller: nameController,
                          labelText: "Name",
                          hintText: "Your Name",
                          textInputAction: TextInputAction.next,
                          validator:
                              (input) => validateName(
                                input,
                                isSubmitted: nameSubmitted,
                              ),
                        ),
                        const SizedBox(height: 31),
                        ThemedInputField(
                          controller: emailController,
                          labelText: "Email",
                          hintText: "your.email@example.com",
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator:
                              (input) => validateEmail(
                                input,
                                isSubmitted: emailSubmitted,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? "Saving..." : "Save Changes",
                onPressed:
                    isFormValid && hasDataChanged && !isSubmitting
                        ? updateProfile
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
