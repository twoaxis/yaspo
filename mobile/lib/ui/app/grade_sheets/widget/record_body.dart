import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';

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
    var gradeController = TextEditingController(text: record.grade);

    return Row(
      children: [
        Expanded(
          child: Text(
            context.read<StudentCubit>().getStudentById(record.studentId)!.name.toLowerCase(),
            style: TextStyle(fontSize: 16, color: colorScheme.onPrimary),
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
                var result = await showCustomDialog(
                  context: context,
                  title: "Update grade",
                  message: "Enter the new grade for this student.",
                  confirmText: "Update",
                  hasInput: true,
                  controller: gradeController,
                  hintText: "Enter new grade",
                );

                if (result == null || !result.$1) return;

                var newGrade = gradeController.text.trim();
                if (newGrade.isEmpty && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Grade cannot be empty"),
                      backgroundColor: colorScheme.primary,
                    ),
                  );
                  return;
                }

                try {
                  await GetIt.I<GradeSheetService>().updateStudentRecord(
                    record.id,
                    sheetId,
                    newGrade,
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
                var result = await showCustomDialog(
                  context: context,
                  title:
                      "Are you sure you want to delete this student's grade?",
                  message: "This action cannot be undone.",
                  confirmText: "Delete",
                );

                if (result == null || !result.$1) return;

                try {
                  await GetIt.I<GradeSheetService>().deleteStudentRecord(
                    sheetId,
                    record.id,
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
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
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
