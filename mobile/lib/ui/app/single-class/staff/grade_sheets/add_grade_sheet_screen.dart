import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddGradeSheetScreen extends StatefulWidget {
  const AddGradeSheetScreen({super.key, this.classId = 'single'});
  final String classId;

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
      var newGradeSheet = await GetIt.I<GradeSheetService>().addGradeSheet(
        gradeNameController.text.trim(),
        isVisible,
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_grade_sheet',
        parameters: {'sheet_name': gradeNameController.text.trim()},
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_grade_sheet',
        parameters: {'status': 'success'},
      );
      if (!mounted) return;
      context.read<GradeSheetCubit>().addGradeSheet(newGradeSheet);
      showTimedModalNotice(
        context: context,
        duration: Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Added grade sheet successfully",
        onComplete: (_) {
          Navigator.pop(context);
        },
      );
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_grade_sheet',
        parameters: {'status': 'failed'},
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
    gradeNameController.dispose();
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
                              'New Grade Sheet',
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
                          controller: gradeNameController,
                          labelText: "Grade Sheet Name",
                          textInputAction: TextInputAction.done,
                          hintText: "Math — Quiz 2 Grades",
                        ),

                        const SizedBox(height: 8),

                        SizedBox(
                          width: 385,
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.8),
                            checkColor: Theme.of(context).colorScheme.surface,
                            title: Text(
                              "Visible",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                              ),
                            ),
                            value: isVisible,
                            onChanged: (v) => setState(() => isVisible = v!),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: isSubmitting ? "Saving..." : "Save Grade Sheet",
                  enabled: !isSubmitting && isFormValid,
                  onPressed: submit,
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
