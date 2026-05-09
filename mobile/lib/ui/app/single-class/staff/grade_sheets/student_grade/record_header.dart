import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/download_csv_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/bulk_add_grade_records_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/choose_student_screen.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class RecordHeader extends StatelessWidget {
  final GradeSheet gradeSheet;
  final Function(bool newVisibility) onUpdatedVisibility;
  final String classId;

  const RecordHeader({
    super.key,
    required this.gradeSheet,
    required this.onUpdatedVisibility,
    this.classId = 'single',
  });

  @override
  Widget build(BuildContext context) {
    var records = context.watch<GradeSheetRecordCubit>().state;
    return Row(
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
            gradeSheet.name,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.upload_file_outlined,
            size: 30,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BulkImportGradesScreen(
                  gradeSheetId: gradeSheet.id,
                  classId: classId,
                ),
              ),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 30,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChooseStudentScreen(
                  gradeSheetId: gradeSheet.id,
                  classId: classId,
                ),
              ),
            );
          },
        ),
        OptionsItem(
          iconKey: Key("${gradeSheet.id}-options"),
          options: [
            OptionTile(
              optionKey: Key("${gradeSheet.id}-delete"),
              label: 'Delete Grade Sheet',
              icon: Icons.delete,
              onTap: () async {
                var result = await showCustomDialog(
                  context: context,
                  title: "Are you sure you want to delete this grade sheet?",
                  message: "This action cannot be undone.",
                  confirmText: "Delete",
                );
                if (!context.mounted) return;
                if (result == null || !result.$1) return;

                await GetIt.I<GradeSheetService>().deleteGradeSheet(
                  gradeSheet.id,
                  classId,
                );
                await GetIt.I<AnalyticsService>().trackEvent(
                  'delete_grade_sheet',
                  parameters: {'status': 'success'},
                );
                if (!context.mounted) return;
                context.read<GradeSheetCubit>().removeGradeSheet(gradeSheet.id);
                showTimedModalNotice(
                  context: context,
                  duration: Duration(seconds: 3),
                  icon: Icons.check_circle_outline,
                  iconColor: Theme.of(context).colorScheme.tertiary,
                  text: "Delete grade sheet successfully",
                  onComplete: (_) {
                    Navigator.pop(context);
                  },
                );
              },
            ),
            OptionTile(
              optionKey: Key("${gradeSheet.id}-update"),
              label: 'Update Visibility',
              icon: Icons.edit_outlined,
              onTap: () async {
                var liveSheet = context
                    .read<GradeSheetCubit>()
                    .state
                    .where((s) => s.id == gradeSheet.id)
                    .firstOrNull;

                if (liveSheet == null) return;

                var result = await showCustomDialog(
                  context: context,
                  title: "Change Visibility",
                  message:
                      "Choose whether this grade is visible to the student.",
                  confirmText: "Update",
                  hasCheckbox: true,
                  initialCheckboxValue: liveSheet.visible ?? false,
                );

                if (result == null) return;
                var (confirmed, newVisibility) = result;
                if (!confirmed) return;

                await GetIt.I<GradeSheetService>().updateGradeSheetVisibility(
                  gradeSheet.id,
                  newVisibility,
                  classId,
                );
                onUpdatedVisibility(newVisibility);
                if (!context.mounted) return;
                showTimedModalNotice(
                  context: context,
                  duration: const Duration(seconds: 3),
                  icon: Icons.check_circle_outline,
                  iconColor: Theme.of(context).colorScheme.tertiary,
                  text: "Update grade sheet visibility successfully",
                  onComplete: (_) {},
                );
              },
            ),
            OptionTile(
              optionKey: Key("${gradeSheet.id}-download"),
              label: 'Download as CSV',
              icon: Icons.download,
              onTap: () async {
                if (records.isEmpty) {
                  showTimedModalNotice(
                    context: context,
                    duration: const Duration(seconds: 3),
                    icon: Icons.warning_amber_rounded,
                    iconColor: Colors.yellow.shade700,
                    text: "No students record in this grade sheet",
                    onComplete: (_) {},
                  );
                  return;
                }

                try {
                  var nameController = TextEditingController();
                  var result = await showCustomDialog(
                    context: context,
                    title: "Download grades as CSV",
                    message: "Enter file name",
                    confirmText: "Download",
                    hasInput: true,
                    controller: nameController,
                    hintText: "Enter file name",
                  );

                  if (!context.mounted) return;
                  if (result == null) return;
                  var (confirmed, _) = result;
                  if (!confirmed) return;

                  var fileName = nameController.text.trim();
                  if (fileName.isEmpty) return;

                  var rows = [
                    ["Student Name", "Grade"],
                  ];

                  for (var r in records) {
                    var student = context.read<StudentCubit>().getStudentById(
                      r.studentId,
                    );
                    rows.add([
                      if (context.mounted)
                        (student?.name ?? "Unknown").toLowerCase(),
                      r.grade,
                    ]);
                  }

                  var didSave = await GetIt.I<DownloadCsvService>().downloadCSV(
                    fileName,
                    rows,
                  );

                  await GetIt.I<AnalyticsService>().trackEvent(
                    'download_grade_sheet_csv',
                    parameters: {'status': 'success'},
                  );
                  if (!context.mounted) return;

                  if (didSave) {
                    showTimedModalNotice(
                      context: context,
                      duration: const Duration(seconds: 3),
                      icon: Icons.check_circle_outline,
                      iconColor: Theme.of(context).colorScheme.tertiary,
                      text: "Download grade sheet CSV successfully",
                      onComplete: (_) {},
                    );
                  } else {
                    showTimedModalNotice(
                      context: context,
                      duration: const Duration(seconds: 3),
                      icon: Icons.error_outline_outlined,
                      iconColor: Theme.of(context).colorScheme.primary,
                      text: "Download canceled",
                      onComplete: (_) {},
                    );
                  }
                } catch (_) {
                  await GetIt.I<AnalyticsService>().trackEvent(
                    'download_grade_sheet_csv',
                    parameters: {'status': 'failed'},
                  );
                  if (!context.mounted) return;
                  showTimedModalNotice(
                    context: context,
                    duration: const Duration(seconds: 3),
                    icon: Icons.error_outline_outlined,
                    iconColor: Theme.of(context).colorScheme.primary,
                    text: "Download grade sheet CSV failed",
                    onComplete: (_) {},
                  );
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
