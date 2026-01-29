import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateStaffScreen extends StatefulWidget {
  final Staff staff;

  const UpdateStaffScreen({super.key, required this.staff});

  @override
  State<UpdateStaffScreen> createState() => _UpdateStaffScreenState();
}

class _UpdateStaffScreenState extends State<UpdateStaffScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  final passwordController = TextEditingController();

  bool changePassword = false;
  bool autoGeneratePassword = true;
  bool sendInstructions = false;
  bool isSubmitting = false;
  bool emailSubmitted = false;

  late Set<Permission> selectedPermissions;

  bool get isFormValid {
    if (changePassword && !autoGeneratePassword) {
      return passwordController.text.trim().isNotEmpty;
    }
    if (emailController.text.trim().isEmpty) return false;
    return true;
  }

  bool get hasChanges {
    if (nameController.text.trim() != widget.staff.name) return true;
    if (emailController.text.trim() != widget.staff.email) return true;
    if (changePassword) return true;
    if (!setEquals(selectedPermissions, widget.staff.permissions.toSet())) {
      return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.staff.name);
    emailController = TextEditingController(text: widget.staff.email);
    selectedPermissions = widget.staff.permissions.toSet();

    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
    });

    for (var controller in [nameController, passwordController]) {
      controller.addListener(() => setState(() {}));
    }
  }

  Future<void> submitUpdate() async {
    setState(() => emailSubmitted = true);
    if (!formKey.currentState!.validate()) return;

    if (selectedPermissions.isEmpty) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: colorScheme.primary,
        text: "Staff must have at least one permission",
        onComplete: (_) {},
      );
      return;
    }
    setState(() => isSubmitting = true);
    try {
      await GetIt.I<StaffService>().updateStaff(
        widget.staff.id,
        name: nameController.text.trim() != widget.staff.name
            ? nameController.text.trim()
            : null,
        email: emailController.text.trim() != widget.staff.email
            ? emailController.text.trim()
            : null,
        updatePermissions: true,
        permissions: selectedPermissions.map((e) => e.name).toList(),
        changePassword: changePassword,
        autoGeneratePassword: autoGeneratePassword,
        password: autoGeneratePassword ? null : passwordController.text.trim(),
        sendInstructions: sendInstructions,
      );

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Staff updated successfully",
        onComplete: (_) {
          Navigator.pop(
            context,
            Staff(
              id: widget.staff.id,
              name: nameController.text.trim(),
              email: emailController.text.trim(),
              permissions: selectedPermissions.toList(),
            ),
          );
          Navigator.pop(context);
        },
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
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.pop(context);
                              },
                              icon: Icon(
                                Icons.arrow_back,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                widget.staff.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ThemedInputField(
                          controller: nameController,
                          labelText: "Name",
                          hintText: '',
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          controller: emailController,
                          labelText: "E-mail",
                          hintText: '',
                          textInputAction: TextInputAction.done,
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        const SizedBox(height: 6),
                        CheckboxListTile(
                          checkColor: Theme.of(context).colorScheme.surface,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            "Change password",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          value: changePassword,
                          onChanged: (v) {
                            setState(() {
                              changePassword = v!;
                              if (!changePassword) sendInstructions = false;
                            });
                          },
                        ),
                        if (changePassword) ...[
                          CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            checkColor: Theme.of(context).colorScheme.surface,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              "Auto-generate password",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            value: autoGeneratePassword,
                            onChanged: (v) =>
                                setState(() => autoGeneratePassword = v!),
                          ),
                          if (!autoGeneratePassword)
                            ThemedInputField(
                              controller: passwordController,
                              labelText: "New Password",
                              hintText: '',
                              textInputAction: TextInputAction.done,
                            ),
                          CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            checkColor: Theme.of(context).colorScheme.surface,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              "Send instructions email",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            value: sendInstructions,
                            onChanged: (v) =>
                                setState(() => sendInstructions = v!),
                          ),
                        ],
                        Divider(
                          color: Theme.of(context).colorScheme.outline,
                          height: 3,
                          thickness: 2.5,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Staff Permissions',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Column(
                          children: Permission.values.map((permission) {
                            return CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              checkColor: Theme.of(context).colorScheme.surface,
                              controlAffinity:
                              ListTileControlAffinity.leading,
                              checkColor: colorScheme.surface,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                permission.name
                                    .replaceAll('_', ' ')
                                    .toLowerCase()
                                    .split(' ')
                                    .map(
                                      (e) =>
                                          e[0].toUpperCase() + e.substring(1),
                                    )
                                    .join(' '),
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              value:
                              selectedPermissions.contains(permission),
                              onChanged: (v) {
                                setState(() {
                                  if (v == true) {
                                    selectedPermissions.add(permission);
                                  } else {
                                    selectedPermissions.remove(permission);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: isSubmitting ? "Updating..." : "Update",
                  enabled: !isSubmitting && isFormValid && hasChanges,
                  onPressed: submitUpdate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
