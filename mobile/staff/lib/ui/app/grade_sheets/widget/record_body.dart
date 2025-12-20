import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet_record.dart';
import 'package:yaspo_staff/model/student/student.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/options/option_tile.dart';
import 'package:yaspo_staff/ui/common/options/options_item.dart';
import 'package:yaspo_staff/ui/common/show_alert_dialog.dart';
import 'package:yaspo_staff/util/student_helper.dart';

class RecordBody extends StatelessWidget {
  const RecordBody({
    super.key,
    required this.sheetId,
    required this.record,
    required this.onDelete,
    required this.students,
    required this.onUpdate,
  });

  final String sheetId;
  final GradeSheetRecord record;
  final VoidCallback onDelete;
  final void Function(GradeSheetRecord updatedRecord) onUpdate;
  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    final gradeController = TextEditingController(text: record.grade);

    return Row(
      children: [
        Expanded(
          child: Text(
            getStudentNameById(record.studentId, students),
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onPrimary,
            ),
          ),
        ),
        Text(
          record.grade,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimary,
          ),
        ),
        const SizedBox(width: 10),


        OptionsItem(
          iconKey: Key("${record.id}-options"),
          options: [
            OptionTile(
              optionKey: Key("${record.id}-update"),
              label: 'Update Grade',
              icon: Icons.edit_outlined,
              onTap: () async {
                gradeController.text = record.grade;
                final result = await showCustomDialog(
                  context: context,
                  title: "Update grade",
                  message: "Enter the new grade for this student.",
                  confirmText: "Update",
                  hasInput: true,
                  controller: gradeController,
                  hintText: "Enter new grade",
                );

                if (result == null || !result.$1) return;

                final newGrade = gradeController.text.trim();
                if (newGrade.isEmpty && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Grade cannot be empty"),
                      backgroundColor: colorScheme.primary
                    ),
                  );
                  return;
                }

                try {
                  await GetIt.I<GradeSheetService>().updateStudentRecord(
                    studentRecordId: record.id,
                    gradeSheetId: sheetId,
                    grade: newGrade,
                  );

                  onUpdate(
                    GradeSheetRecord(
                      id: record.id,
                      studentId: record.studentId,
                      grade: newGrade,
                    ),
                  );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(
                        content: Text('Grade updated successfully'),
                        backgroundColor: colorScheme.tertiary,
                      ),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(
                        content: Text("Failed to update grade"),
                        backgroundColor: colorScheme.primary,
                      ),
                    );
                  }
                }
              },
            ),

            OptionTile(
              optionKey: Key("${record.id}-delete"),
              label: 'Delete Record',
              icon: Icons.delete,
              onTap: () async {
                final result = await showCustomDialog(
                  context: context,
                  title: "Are you sure you want to delete this student's grade?",
                  message: "This action cannot be undone.",
                  confirmText: "Delete",
                );

                if (result == null || !result.$1) return;

                try {
                  await GetIt.I<GradeSheetService>().deleteStudentRecord(
                    gradeSheetId: sheetId,
                    studentRecordId: record.id,
                  );

                  onDelete();

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Record deleted successfully'),
                        backgroundColor: colorScheme.tertiary,
                      ),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text("Failed to delete record"),
                        backgroundColor: colorScheme.primary,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
