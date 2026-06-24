import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/exceptions/assignment_exception.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateAssignmentScreen extends StatefulWidget {
  const UpdateAssignmentScreen({super.key, required this.assignments, this.classId = 'single'});

  final Assignment assignments;
  final String classId;

  @override
  State<UpdateAssignmentScreen> createState() => _UpdateAssignmentScreenState();
}

class _UpdateAssignmentScreenState extends State<UpdateAssignmentScreen> {
  final assignmentController = TextEditingController();
  final descriptionController = TextEditingController();
  final dueDateController = TextEditingController();
  final totalMarksController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool visible = true;
  bool isButtonEnabled = false;
  bool isSubmitting = false;
  bool isSubmitted = false;
  DateTime? _selectedDueDate;
  late String _initialTitle;
  late String _initialDescription;
  late String _initialDueDate;
  late String _initialMaxGrade;

  @override
  void initState() {
    super.initState();
    var assignment = widget.assignments;
    _initialTitle = assignment.title;
    _initialDescription = assignment.description;
    _initialMaxGrade = assignment.maxGrade.toString();
    visible = assignment.isVisible;

    DateTime due;
    try {
      due = DateTime.parse(assignment.dueDate);
    } catch (_) {
      due = DateFormat('dd/MM/yyyy').parse(assignment.dueDate.trim());
    }

    _selectedDueDate = due;
    _initialDueDate = DateFormat('dd/MM/yyyy HH:mm').format(due);

    assignmentController.text = _initialTitle;
    descriptionController.text = _initialDescription;
    totalMarksController.text = _initialMaxGrade;
    dueDateController.text = _initialDueDate;

    assignmentController.addListener(checkInput);
    descriptionController.addListener(checkInput);
    dueDateController.addListener(checkInput);
    totalMarksController.addListener(checkInput);
  }

  void checkInput() {
    bool hasChanges =
        assignmentController.text.trim() != _initialTitle ||
        descriptionController.text.trim() != _initialDescription ||
        totalMarksController.text.trim() != _initialMaxGrade ||
        dueDateController.text.trim() != _initialDueDate ||
        visible != widget.assignments.isVisible;
    bool allFilled =
        assignmentController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty &&
        totalMarksController.text.trim().isNotEmpty &&
        dueDateController.text.trim().isNotEmpty;
    setState(() {
      isButtonEnabled = hasChanges && allFilled;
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
    var pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      if (!context.mounted) return;
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDueDate ?? DateTime.now()),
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
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year} '
            '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
        checkInput();
      }
    }
  }

  Future<void> submitAssignment() async {
    setState(() => isSubmitted = true);
    if (!formKey.currentState!.validate()) return;
    setState(() => isSubmitting = true);
    try {
      await GetIt.I<AssignmentService>().updateAssignment(
        widget.assignments.id,
        assignmentController.text.trim(),
        descriptionController.text.trim(),
        int.parse(totalMarksController.text.trim()),
        _selectedDueDate!.toIso8601String(),
        visible,
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'update_assignment',
        parameters: {'status': 'success'},
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: 'Assignment updated successfully',
        onComplete: (_) {
          Navigator.pop(
            context,
            Assignment(
              id: widget.assignments.id,
              title: assignmentController.text.trim(),
              description: descriptionController.text.trim(),
              maxGrade: int.parse(totalMarksController.text.trim()),
              dueDate: dueDateController.text.trim(),
              author: widget.assignments.author,
              isVisible: visible,
            ),
          );
          Navigator.pop(context);
        },
      );
    } on AssignmentNotFound {
      if (mounted) {
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_assignment',
          parameters: {'status': 'failed', 'error': 'assignment_not_found'},
        );
        if (!mounted) return;
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: 'Assignment not found',
          onComplete: (_) {},
        );
      }
    } catch (_) {
      if (mounted) {
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_assignment',
          parameters: {'status': 'failed', 'error': 'unknown_error'},
        );
        if (!mounted) return;
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: 'Failed to update assignment',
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
                      'Edit Assignment',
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
                    autovalidateMode: isSubmitted
                        ? AutovalidateMode.always
                        : AutovalidateMode.disabled,
                    child: Column(
                      children: [
                        ThemedInputField(
                          labelText: 'Assignment Title',
                          hintText: 'Algebra Worksheet 1',
                          controller: assignmentController,
                          textInputAction: TextInputAction.next,
                          validator: (val) =>
                              val!.trim().isEmpty ? 'Title is required' : null,
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          labelText: 'Description',
                          hintText: 'Assignment Content',
                          controller: descriptionController,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.multiline,
                          validator: (val) => val!.trim().isEmpty
                              ? 'Description is required'
                              : null,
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
                          validator: (val) => val!.trim().isEmpty
                              ? 'Due date is required'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        ThemedInputField(
                          labelText: 'Total Marks',
                          hintText: '100',
                          controller: totalMarksController,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          validator: (val) => val!.trim().isEmpty
                              ? 'Total marks required'
                              : null,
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
                              checkInput();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? 'Updating...' : 'Update Assignment',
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
