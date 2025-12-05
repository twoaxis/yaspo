import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AddGradeSheetScreen extends StatefulWidget {
  const AddGradeSheetScreen({super.key});

  @override
  State<AddGradeSheetScreen> createState() => _AddGradeSheetScreenState();
}

class _AddGradeSheetScreenState extends State<AddGradeSheetScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController gradeNameController = TextEditingController();

  bool isVisible = false;
  bool isSubmitting = false;

  bool get isFormValid => gradeNameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    gradeNameController.addListener(() => setState(() {}));
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final newGradeSheet = await GetIt.I<GradeSheetService>().addGradeSheet(
        name: gradeNameController.text.trim(),
        visible: isVisible,
      );

      if (!mounted) return;

      context.read<GradeSheetCubit>().addGradeSheet(newGradeSheet);

      Navigator.pop(context, newGradeSheet);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to add grade sheet'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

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
                      'New Grade Sheet',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                const Text("Grade Sheet Name:", style: TextStyle(fontSize: 16)),
                const SizedBox(height: 5),

                CustomTextField(
                  controller: gradeNameController,
                  obscureText: false,
                  textInputAction: TextInputAction.done,
                  hintText: "Math — Quiz 2 Grades",
                ),

                const SizedBox(height: 15),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: colorScheme.primary.withValues(alpha: 0.8),
                  checkColor: colorScheme.surface,
                  title: Text(
                    "Visible",
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 16,
                    ),
                  ),
                  value: isVisible,
                  onChanged: (v) => setState(() => isVisible = v!),
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(
          text: isSubmitting ? "Saving..." : "Save Grade Sheet",
          enabled: !isSubmitting && isFormValid,
          onPressed: submit,
        ),
      ),
    );
  }
}
