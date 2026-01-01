import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateStaffScreen extends StatefulWidget {
  const UpdateStaffScreen({super.key});

  @override
  State<UpdateStaffScreen> createState() => _UpdateStaffScreenState();
}

class _UpdateStaffScreenState extends State<UpdateStaffScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool regeneratePassword = true;
  bool sendInstructions = false;
  bool isSubmitting = false;
  String? emailErrorMessage;

  final Set<Permission> selectedPermissions = {
    Permission.EDUCATOR,
    Permission.MANAGE_TENANT,
    Permission.MANAGE_BILLING,
  };

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (regeneratePassword &&
        !autoGeneratePassword &&
        passwordController.text.trim().isEmpty) {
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

  Future<void> submitUpdate() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      // await GetIt.I<StaffService>().updateStaff(
      //   nameController.text.trim(),
      //   emailController.text.trim(),
      //   regeneratePassword,
      //   autoGeneratePassword,
      //   autoGeneratePassword ? null : passwordController.text.trim(),
      //   selectedPermissions.toList(),
      // );

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: colorScheme.tertiary,
        text: "Staff updated successfully",
        onComplete: (_) {
          Navigator.pop(context, true);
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(
                                Icons.arrow_back,
                                size: 25,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                            Text(
                              'Update Staff',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimary,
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
                          labelText: "E-mail",
                          textInputAction: TextInputAction.next,
                          hintText: "ahmedElbelehy@twoaxis.org",
                        ),
                        const SizedBox(height: 10),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor:
                          colorScheme.primary.withValues(alpha: 0.8),
                          checkColor: colorScheme.surface,
                          title: Text(
                            "Regenerate Password",
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                          value: regeneratePassword,
                          onChanged: (value) {
                            setState(() {
                              regeneratePassword = value!;
                              if (!regeneratePassword) {
                                autoGeneratePassword = false;
                                sendInstructions = false;
                              }
                            });
                          },
                        ),
                        if (regeneratePassword) ...[
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor:
                            colorScheme.primary.withValues(alpha: 0.8),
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
                                if (!autoGeneratePassword) {
                                  sendInstructions = false;
                                }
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
                            const SizedBox(height: 7),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                              ListTileControlAffinity.leading,
                              activeColor:
                              colorScheme.primary.withValues(alpha: 0.8),
                              checkColor: colorScheme.surface,
                              title: Text(
                                "Send E-mail Instructions.",
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 16,
                                ),
                              ),
                              value: sendInstructions,
                              onChanged: (v) {
                                setState(() {
                                  sendInstructions = v!;
                                });
                              },
                            ),
                          ],
                        ],
                        Divider(
                          color:
                          Theme.of(context).colorScheme.onSecondary,
                          height: 2,
                          thickness: 2.5,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Staff Permissions',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        Column(
                          children: Permission.values.map((permission) {
                            var label = permission.name
                                .replaceAll('_', ' ')
                                .toLowerCase().split(' ').map((e) =>
                            e[0].toUpperCase() + e.substring(1)).join(' ');

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity:
                              ListTileControlAffinity.leading,
                              activeColor:
                              colorScheme.primary.withValues(alpha: 0.8),
                              checkColor: colorScheme.surface,
                              title: Text(
                                label,
                                style: TextStyle(
                                  color: colorScheme.onPrimary,
                                  fontSize: 16,
                                ),
                              ),
                              value:
                              selectedPermissions.contains(permission),
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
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
                  onPressed: submitUpdate,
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
