import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController staffNameController = TextEditingController();
  final TextEditingController staffEmailController = TextEditingController();
  final TextEditingController staffPasswordController = TextEditingController();

  bool autoGeneratePassword = false;
  bool sendInstructions = true;

  bool isButtonEnabled = false;
  bool isSubmitting = false;

  void checkInput() {
    setState(() {
      isButtonEnabled =
          (staffNameController.text.trim().isNotEmpty &&
          staffEmailController.text.trim().isNotEmpty &&
          staffPasswordController.text.trim().isNotEmpty);
    });
  }

  @override
  void initState() {
    staffNameController.addListener(checkInput);
    staffEmailController.addListener(checkInput);
    staffPasswordController.addListener(checkInput);
    super.initState();
  }

  @override
  void dispose() {
    staffNameController.dispose();
    staffEmailController.dispose();
    staffPasswordController.dispose();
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
                      'Add Staff',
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
                  controller: staffNameController,
                  obscureText: false,
                  textInputAction: TextInputAction.next,
                  hintText: "Ahmed Elbelehy",
                ),
                const SizedBox(height: 20),
                const Text("Email:"),
                const SizedBox(height: 5),
                CustomTextField(
                  controller: staffEmailController,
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
                    controller: staffPasswordController,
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
          onPressed: () {
            if (formKey.currentState!.validate()) {}
          },
          child: Text(
            "Add member",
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
