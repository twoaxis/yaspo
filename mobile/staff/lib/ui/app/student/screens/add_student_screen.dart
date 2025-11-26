import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_staff/values/spaces.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';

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
                const Text("Name:"),
                const SizedBox(height: 5),
                CustomTextField(
                  controller: nameController,
                  obscureText: false,
                  textInputAction: TextInputAction.next,
                  hintText: "Ahmed Elbelehy",
                ),
                const SizedBox(height: 20),
                const Text("Email:", style: TextStyle(color: Colors.black)),
                const SizedBox(height: 5),
                CustomTextField(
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
                  const Text("Password:"),
                  const SizedBox(height: 5),
                  CustomTextField(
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
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            backgroundColor: colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () async {
            if (!formKey.currentState!.validate()) return;

            if (!autoGeneratePassword &&
                passwordController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Password is required")),
              );
              return;
            }

            final newStudent = await GetIt.I<StudentService>().addStudent(
              name: nameController.text.trim(),
              email: emailController.text.trim(),
              autoGenerate: autoGeneratePassword,
              password: autoGeneratePassword
                  ? null
                  : passwordController.text.trim(),
            );
            if (context.mounted) {
              context.read<StudentCubit>().addStudent(newStudent);
            }
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Text(
            "Add student",
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.surface,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
