import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AddStudentGradeScreen extends StatefulWidget {
  const AddStudentGradeScreen({super.key});

  @override
  State<AddStudentGradeScreen> createState() => _AddStudentGradeScreenState();
}

class _AddStudentGradeScreenState extends State<AddStudentGradeScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController gradeNameController = TextEditingController();

  @override
  void dispose() {
    gradeNameController.dispose();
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
                      'Ahmed Elbelehy',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
                const Text("Grade:", style: TextStyle(fontSize: 16)),
                const SizedBox(height: 5),

                CustomTextField(
                  controller: gradeNameController,
                  obscureText: false,
                  textInputAction: TextInputAction.done,
                  hintText: "A+",
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(text: "Save Grade student", onPressed: () {}),
      ),
    );
  }
}
