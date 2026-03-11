import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddStudentGradeScreen extends StatefulWidget {
  final String gradeSheetId;
  final String studentId;
  final String studentName;
  final String classId;

  const AddStudentGradeScreen({
    super.key,
    required this.gradeSheetId,
    required this.studentId,
    required this.studentName,
    this.classId = 'single',
  });

  @override
  State<AddStudentGradeScreen> createState() => _AddStudentGradeScreenState();
}

class _AddStudentGradeScreenState extends State<AddStudentGradeScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController gradeController = TextEditingController();

  bool isSubmitting = false;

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
    });

    try {
      var record = await GetIt.I<GradeSheetService>().addStudentRecord(
        widget.studentId,
        widget.gradeSheetId,
        gradeController.text.trim(),
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student_record',
        parameters: {'status': 'success'},
      );
      if (!mounted) return;
      context.read<GradeSheetRecordCubit>().addStudentRecord(record);
      showTimedModalNotice(
        context: context,
        duration: Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Added student grade successfully",
        onComplete: (_) {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      );
    } on NotGradeSheetFound {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student_record',
        parameters: {'status': 'failed', 'error': 'grade_sheet_not_found'},
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "Grade Sheet not found",
        onComplete: (_) {},
      );
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_student_record',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "An error has occurred",
        onComplete: (_) {},
      );
    } catch (e) {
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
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
                              widget.studentName,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        ThemedInputField(
                          controller: gradeController,
                          labelText: "Grade",
                          textInputAction: TextInputAction.done,
                          hintText: "A+",
                          validator: (v) =>
                              v == null || v.isEmpty ? "Enter a grade" : null,
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                PrimaryButton(
                  text: isSubmitting ? "Saving..." : "Save Student’s Grade ",
                  enabled: !isSubmitting && isFormValid,
                  onPressed: saveGrade,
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
