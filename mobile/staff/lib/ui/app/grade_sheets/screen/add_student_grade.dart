import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/exception_container.dart';
import 'package:yaspo_staff/ui/common/input/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AddStudentGradeScreen extends StatefulWidget {
  final String gradeSheetId;
  final String studentId;
  final String studentName;

  const AddStudentGradeScreen({
    super.key,
    required this.gradeSheetId,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<AddStudentGradeScreen> createState() => _AddStudentGradeScreenState();
}

class _AddStudentGradeScreenState extends State<AddStudentGradeScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController gradeController = TextEditingController();

  bool isSubmitting = false;
  String? errorMessage;

  bool get isFormValid => gradeController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    gradeController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    gradeController.dispose();
    super.dispose();
  }

  Future<void> saveGrade() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isSubmitting = true;
      errorMessage = null;
    });

    try {
      final record = await GetIt.I<GradeSheetService>().addStudentRecord(
        studentId: widget.studentId,
        gradeSheetId: widget.gradeSheetId,
        grade: gradeController.text.trim(),
      );
      if (!mounted) return;
      context.read<GradeSheetRecordCubit>().addStudentRecord(record);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Complete add student grade.'),
          backgroundColor: colorScheme.tertiary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
      Navigator.pop(context);
    } on NotGradeSheetFound {
      setState(() {
        errorMessage = "Grade sheet not found.";
      });
    } catch (_) {
      setState(() {
        errorMessage = "Failed to save grade. Please try again.";
      });
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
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
                      widget.studentName,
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
                  controller: gradeController,
                  obscureText: false,
                  textInputAction: TextInputAction.done,
                  hintText: "A+",
                  validator: (v) =>
                      v == null || v.isEmpty ? "Enter a grade" : null,
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 10),
                  ExceptionContainer(loginException: errorMessage!),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(
          text: isSubmitting ? "Saving..." : "Save Grade Student",
          enabled: !isSubmitting && isFormValid,
          onPressed: saveGrade,
        ),
      ),
    );
  }
}
