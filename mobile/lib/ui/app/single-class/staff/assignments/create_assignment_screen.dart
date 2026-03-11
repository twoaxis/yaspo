import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class CreateAssignmentScreen extends StatefulWidget {
  const CreateAssignmentScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  final TextEditingController assignmentController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController totalMarksController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool visible = true;
  bool isButtonEnabled = false;
  bool isSubmitting = false;

  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    assignmentController.addListener(checkInput);
    descriptionController.addListener(checkInput);
    dueDateController.addListener(checkInput);
    totalMarksController.addListener(checkInput);
  }

  void checkInput() {
    setState(() {
      isButtonEnabled =
          assignmentController.text.trim().isNotEmpty &&
          descriptionController.text.trim().isNotEmpty &&
          dueDateController.text.trim().isNotEmpty &&
          totalMarksController.text.trim().isNotEmpty &&
          _selectedDueDate != null;
    });
  }

  @override
  void dispose() {
    assignmentController.dispose();
    descriptionController.dispose();
    dueDateController.dispose();
    totalMarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Theme.of(context).colorScheme.surface,
              secondary: Theme.of(context).colorScheme.secondary,
              surface: Theme.of(context).colorScheme.surface,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (!context.mounted) return;
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        DateTime picked = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        if (picked.isBefore(DateTime.now())) {
          if (!context.mounted) return;
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: Theme.of(context).colorScheme.primary,
            text: 'Due date cannot be in the past',
            onComplete: (_) {},
          );
          return;
        }

        _selectedDueDate = picked;
        dueDateController.text =
            '${picked.day.toString().padLeft(2, '0')}/'
            '${picked.month.toString().padLeft(2, '0')}/'
            '${picked.year} '
            '${pickedTime.hour.toString().padLeft(2, '0')}:'
            '${pickedTime.minute.toString().padLeft(2, '0')}';
        checkInput();
      }
    }
  }

  Future<void> submitAssignment() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      var user = context.read<UserCubit>().state!;
      var dueDate = _selectedDueDate!.toIso8601String();

      var newAssignment = await GetIt.I<AssignmentService>().addAssignment(
        assignmentController.text.trim(),
        descriptionController.text.trim(),
        int.parse(totalMarksController.text.trim()),
        dueDate,
        user.name,
        widget.classId,
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'add_assignment',
        parameters: {'status': 'success'},
      );

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: 'Assignment created successfully',
        onComplete: (_) {
          Navigator.pop(context, newAssignment);
        },
      );
    } catch (e) {
      if (mounted) {
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_assignment',
          parameters: {'status': 'failed'},
        );
        if (!mounted) return;
        String msg = 'Failed to create assignment';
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
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: Theme.of(context).colorScheme.onSurface,
                      size: 25,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Create New Assignment',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        ThemedInputField(
                          labelText: 'Assignment Title',
                          hintText: 'Algebra Worksheet 1',
                          controller: assignmentController,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          labelText: 'Description',
                          hintText: 'Assignment Content',
                          controller: descriptionController,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.multiline,
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          labelText: 'Due Date',
                          hintText: '10/10/2025',
                          controller: dueDateController,
                          textInputAction: TextInputAction.next,
                          suffixIcon: Icons.calendar_today_outlined,
                          readonly: true,
                          ontap: () => _pickDate(context),
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          labelText: 'Total Marks',
                          hintText: '100',
                          controller: totalMarksController,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Theme.of(
                            context,
                          ).colorScheme.primary.withAlpha(204),
                          checkColor: Theme.of(context).colorScheme.surface,
                          title: Text(
                            "Visible",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 16,
                            ),
                          ),
                          value: visible,
                          onChanged: (value) {
                            setState(() {
                              visible = value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? 'Creating...' : 'Create Assignment',
                onPressed: submitAssignment,
                enabled: isButtonEnabled && !isSubmitting,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
