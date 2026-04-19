import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class RecordWidget extends StatelessWidget {
  const RecordWidget({
    super.key,
    required this.sheetId,
    required this.record,
    required this.onDelete,
    required this.students,
    required this.onUpdate,
    this.classId = 'single',
  });

  final String sheetId;
  final GradeSheetRecord record;
  final VoidCallback onDelete;
  final void Function(GradeSheetRecord updatedRecord) onUpdate;
  final List<Student> students;
  final String classId;

  @override
  Widget build(BuildContext context) {
    var gradeController = TextEditingController(text: record.grade);

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (modalContext) {
            return Padding(
              padding: const EdgeInsets.all(fullscreenSpacing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OptionTile(
                    optionKey: Key("${record.id}-update"),
                    label: 'Update Grade',
                    icon: Icons.edit_outlined,
                    onTap: () async {
                      Navigator.pop(modalContext);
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
                        showTimedModalNotice(
                          context: context,
                          duration: const Duration(seconds: 3),
                          icon: Icons.error_outline_outlined,
                          iconColor: Theme.of(context).colorScheme.primary,
                          text: "Grade cannot be empty",
                          onComplete: (_) {},
                        );
                      }

                      try {
                        await GetIt.I<GradeSheetService>().updateStudentRecord(
                          record.id,
                          sheetId,
                          newGrade,
                          classId,
                        );
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'update_student_grade',
                          parameters: {'status': 'success'},
                        );
                        onUpdate(
                          GradeSheetRecord(
                            id: record.id,
                            studentId: record.studentId,
                            grade: newGrade,
                          ),
                        );

                        if (context.mounted) {
                          showTimedModalNotice(
                            context: context,
                            duration: const Duration(seconds: 3),
                            icon: Icons.check_circle_outline,
                            iconColor: Theme.of(context).colorScheme.tertiary,
                            text: "Grade update successfully",
                            onComplete: (_) {},
                          );
                        }
                      } catch (_) {
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'update_student_grade',
                          parameters: {'status': 'failed'},
                        );
                        if (context.mounted) {
                          showTimedModalNotice(
                            context: context,
                            duration: const Duration(seconds: 3),
                            icon: Icons.error_outline_outlined,
                            iconColor: Theme.of(context).colorScheme.primary,
                            text: "Failed to update grade",
                            onComplete: (_) {},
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
                      Navigator.pop(modalContext);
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
                          classId,
                        );
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'delete_student_grade',
                          parameters: {'status': 'success'},
                        );
                        if (context.mounted) {
                          showTimedModalNotice(
                            context: context,
                            duration: const Duration(seconds: 3),
                            icon: Icons.check_circle_outline,
                            iconColor: Theme.of(context).colorScheme.tertiary,
                            text: "Record delete successfully",
                            onComplete: (_) {},
                          );
                        }
                        onDelete();
                      } on NotGradeSheetFound {
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'delete_student_grade',
                          parameters: {
                            'status': 'failed',
                            'error': 'grade_sheet_not_found',
                          },
                        );
                        if (context.mounted) {
                          showTimedModalNotice(
                            context: context,
                            duration: const Duration(seconds: 3),
                            icon: Icons.error_outline_outlined,
                            iconColor: Theme.of(context).colorScheme.primary,
                            text: "Grade Sheet not found",
                            onComplete: (_) {},
                          );
                        }
                      } catch (_) {
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'delete_student_grade',
                          parameters: {
                            'status': 'failed',
                            'error': 'unknown_error',
                          },
                        );
                        if (context.mounted) {
                          showTimedModalNotice(
                            context: context,
                            duration: const Duration(seconds: 3),
                            icon: Icons.error_outline_outlined,
                            iconColor: Theme.of(context).colorScheme.primary,
                            text: "Failed to delete record",
                            onComplete: (_) {},
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        child: Row(
          children: [
            ClipRRect(
              child: Image.asset(
                "assets/images/profile_picture.png",
                width: 45,
                height: 45,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 17),
            Expanded(
              child: Text(
                context
                    .read<StudentCubit>()
                    .getStudentById(record.studentId)!
                    .name,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Text(
              record.grade,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
