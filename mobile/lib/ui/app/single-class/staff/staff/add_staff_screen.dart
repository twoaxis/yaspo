import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool sendInstructions = false;
  bool isSubmitting = false;
  bool emailSubmitted = false;
  final Set<Permission> selectedPermissions = {};
  final Set<String> selectedClassIds = {};

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (!autoGeneratePassword && passwordController.text.trim().isEmpty) {
      return false;
    }
    if (selectedPermissions.isEmpty) return false;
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

  Future<void> submitStaff() async {
    setState(() => emailSubmitted = true);
    if (!formKey.currentState!.validate()) return;

    if (selectedPermissions.isEmpty) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "Staff must have at least one permission",
        onComplete: (_) {},
      );
      return;
    }

    setState(() => isSubmitting = true);
    try {
      var newStaff = await GetIt.I<StaffService>().addStaff(
        nameController.text.trim(),
        emailController.text.trim(),
        autoGeneratePassword,
        autoGeneratePassword ? null : passwordController.text.trim(),
        sendInstructions,
        permissions: selectedPermissions.toList(),
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_staff',
        parameters: {
          'status': 'success',
          'is_educator': selectedPermissions
              .contains(Permission.EDUCATOR)
              .toString(),
          'class_count': selectedClassIds.length,
        },
      );
      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Staff added successfully",
        onComplete: (_) {
          if (mounted) Navigator.pop(context, newStaff);
        },
      );
    } on EmailAlreadyExist {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_staff',
        parameters: {'status': 'failed', 'error': 'staff_exists'},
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
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_staff',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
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
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                              'Add Staff',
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
                          labelText: "E-mail",
                          textInputAction: TextInputAction.next,
                          hintText: "ahmedElbelehy@twoaxis.org",
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Theme.of(
                            context,
                          ).colorScheme.primary.withAlpha(204),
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
                        ],
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Theme.of(
                            context,
                          ).colorScheme.primary.withAlpha(204),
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
                              value: selectedPermissions.contains(permission),
                              onChanged: (v) {
                                setState(() {
                                  if (v!) {
                                    selectedPermissions.add(permission);
                                  } else {
                                    selectedPermissions.remove(permission);
                                    if (permission == Permission.EDUCATOR) {
                                      selectedClassIds.clear();
                                    }
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: isSubmitting ? "Adding..." : "New member",
                  onPressed: submitStaff,
                  enabled: !isSubmitting && isFormValid,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
