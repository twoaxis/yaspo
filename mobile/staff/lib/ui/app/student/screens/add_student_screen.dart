import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool sendInstructions = true;

  bool isButtonEnabled = false;
  bool isSubmitting = false;

  void checkInput() {
    setState(() {
      isButtonEnabled =
          (nameController.text.trim().isNotEmpty &&
          emailController.text.trim().isNotEmpty &&
          passwordController.text.trim().isNotEmpty);
    });
  }

  @override
  void initState() {
    nameController.addListener(checkInput);
    emailController.addListener(checkInput);
    passwordController.addListener(checkInput);
    super.initState();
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

                const SizedBox(height: 30),

                CustomTextField(
                  labelText: 'Name:',
                  controller: nameController,
                  obscureText: false,
                  textInputAction: TextInputAction.next,
                  hintText: "Ahmed Elbelehy",
                ),
                const SizedBox(height: 20),

                CustomTextField(
                  labelText: 'Email:',
                  controller: emailController,
                  obscureText: false,
                  textInputAction: TextInputAction.done,
                  hintText: "ahmedElbelehy@twoaxis.org",
                ),
                const SizedBox(height: 20),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: colorScheme.primary.withValues(alpha: 0.8),
                  checkColor: colorScheme.surface,
                  checkboxScaleFactor: 1.2,
                  title: Text(
                    "Autogenerate a password",
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                    ),
                  ),
                  value: autoGeneratePassword,
                  onChanged: (value) {
                    setState(() {
                      autoGeneratePassword = value!;
                      if (autoGeneratePassword) {
                        sendInstructions = true;
                      }
                    });
                  },
                ),

                if (!autoGeneratePassword) ...[
                  CustomTextField(
                    labelText: 'Password:',
                    controller: passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    hintText: "•••••••••••••••••",
                  ),
                  const SizedBox(height: 10),
                ],

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: colorScheme.primary.withValues(alpha: 0.8),
                  checkColor: colorScheme.surface,
                  checkboxScaleFactor: 1.2,
                  title: Text(
                    "Send user instructions on how to login.",
                    style: TextStyle(
                      color: autoGeneratePassword
                          ? colorScheme.surfaceContainer.withValues(alpha: 0.5)
                          : colorScheme.onPrimary,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                    ),
                  ),
                  value: sendInstructions,
                  onChanged: autoGeneratePassword
                      ? null
                      : (value) {
                          setState(() {
                            sendInstructions = value!;
                          });
                        },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: PrimaryButton(
        text: 'Add Student',
        onPressed: () {
          if (formKey.currentState!.validate()) {}
        },
        isButtonEnabled: isButtonEnabled,
        isSubmitting: isSubmitting,
      ),
    );
  }
}
