import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class CreateAssignmentScreen extends StatefulWidget {
  const CreateAssignmentScreen({super.key});

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  bool visible = true;
  TextEditingController assignmentController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController dueDateController = TextEditingController();
  TextEditingController totalMarksController = TextEditingController();

  DateTime? _selectedDueDate;

  Future<void> _pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colorScheme.primary,
              onPrimary: Colors.white,
              secondary: colorScheme.secondary,
              surface: colorScheme.surface,
              onSurface: colorScheme.onSurface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _selectedDueDate = picked;
      dueDateController.text =
          '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/'
          '${picked.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text('Create New Assignment', style: TextStyle(fontSize: 24)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SingleChildScrollView(
                child: Expanded(
                  child: Column(
                    children: [
                      ThemedInputField(
                        labelText: 'Assignment Title',
                        hintText: 'Algebra Worksheet 1',
                        controller: assignmentController,
                        textInputAction: TextInputAction.next,
                      ),
                      ThemedInputField(
                        labelText: 'Description',
                        hintText: 'Assignment Content',
                        controller: descriptionController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.multiline,
                      ),
                      ThemedInputField(
                        labelText: 'Due Date',
                        hintText: '10/10/2025',
                        controller: dueDateController,
                        textInputAction: TextInputAction.next,
                        suffixIcon: Icons.calendar_today_outlined,
                        readonly: true,
                        ontap: () => _pickDate(context),
                      ),
                      ThemedInputField(
                        labelText: 'Total Marks',
                        hintText: '100',
                        controller: totalMarksController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.number,
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: colorScheme.primary.withAlpha(204),
                        checkColor: colorScheme.surface,
                        title: Text(
                          "Visible",
                          style: TextStyle(
                            color: colorScheme.onPrimary,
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
              PrimaryButton(
                text: 'Create Assignment',
                onPressed: () {
                  if (assignmentController.text.isNotEmpty &&
                      descriptionController.text.isNotEmpty &&
                      dueDateController.text.isNotEmpty &&
                      totalMarksController.text.isNotEmpty &&
                      _selectedDueDate != null) {
                    var newAssignment = {
                      'title': assignmentController.text,
                      'description': descriptionController.text,
                      'dueDate': _selectedDueDate,
                      'totalMarks': totalMarksController.text,
                      'isCompleted': false,
                    };

                    Navigator.pop(context, newAssignment);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please fill all fields'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
