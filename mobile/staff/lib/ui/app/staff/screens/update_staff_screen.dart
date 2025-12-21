import 'package:flutter/material.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/exception_container.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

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

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (regeneratePassword && !autoGeneratePassword && passwordController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    for (final controller in [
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
  final Set<Permission> selectedPermissions = {
    Permission.EDUCATOR,
    Permission.MANAGE_TENANT,
    Permission.MANAGE_BILLING,
  };


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 27),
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
                      'Add Staff',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Text("Name:"),
                const SizedBox(height: 5),
                CustomTextField(
                  controller: nameController,
                  obscureText: false,
                  textInputAction: TextInputAction.next,
                  hintText: "Ahmed Elbelehy",
                ),
                const SizedBox(height: 15),
                const Text("Email:", style: TextStyle(color: Colors.black)),
                const SizedBox(height: 5),
                CustomTextField(
                  controller: emailController,
                  obscureText: false,
                  textInputAction: TextInputAction.next,
                  hintText: "ahmedElbelehy@twoaxis.org",
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: colorScheme.primary.withValues(alpha: 0.8),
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
                    activeColor: colorScheme.primary.withValues(alpha: 0.8),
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
                    const Text("New Password:"),
                    const SizedBox(height: 5),
                    CustomTextField(
                      controller: passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      hintText: "•••••••••••••••••",
                    ),
                    const SizedBox(height: 7),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: colorScheme.primary.withValues(alpha: 0.8),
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
                if (emailErrorMessage != null) ...[
                  const SizedBox(height: 8),
                  ExceptionContainer(loginException: emailErrorMessage!),
                ],
                Divider(
                  color: Theme.of(context).colorScheme.onSecondary,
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
                    final label = permission
                        .name
                        .replaceAll('_', ' ')
                        .toLowerCase()
                        .split(' ')
                        .map((e) => e[0].toUpperCase() + e.substring(1))
                        .join(' ');

                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: colorScheme.primary.withValues(alpha: 0.8),
                      checkColor: colorScheme.surface,
                      title: Text(
                        label,
                        style: TextStyle(
                          color: colorScheme.onPrimary,
                          fontSize: 16,
                        ),
                      ),
                      value: selectedPermissions.contains(permission),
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
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(
          text: isSubmitting ? "Updating..." : "Update",
          onPressed: () {},
          enabled: !isSubmitting && isFormValid,
        ),
      ),
    );
  }
}
