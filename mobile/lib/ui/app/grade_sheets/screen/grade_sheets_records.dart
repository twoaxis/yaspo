import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/download_csv_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/screen/choose_student.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/widget/record_body.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class GradeSheetRecordScreen extends StatefulWidget {
  final GradeSheet gradeSheet;
  final Function(bool newVisibility) onUpdatedVisibility;

  const GradeSheetRecordScreen({
    super.key,
    required this.gradeSheet,
    required this.onUpdatedVisibility,
  });

  @override
  State<GradeSheetRecordScreen> createState() => _GradeSheetRecordScreenState();
}

class _GradeSheetRecordScreenState extends State<GradeSheetRecordScreen> {
  bool loading = false;
  bool error = false;
  String searchQuery = '';
  final searchController = TextEditingController();
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchRecords();
  }

  Future<void> fetchRecords() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = false;
      errorMessage = null;
    });

    try {
      var records = await GetIt.I<GradeSheetService>().getRecords(
        widget.gradeSheet.id,
      );

      if (mounted) {
        context.read<GradeSheetRecordCubit>().setGradeSheetRecords(records);
      }
    } on NotGradeSheetFound {
      setState(() {
        error = true;
        errorMessage = "This grade sheet does not found.";
      });
    } catch (_) {
      setState(() {
        error = true;
        errorMessage = "Failed to load grade sheet records. Please try again.";
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var records = context.watch<GradeSheetRecordCubit>().state;
    var students = context.read<StudentCubit>().state;

    var filtered = records.where((r) {
      var name = context.read<StudentCubit>().getStudentById(r.studentId)!.name.toLowerCase();

      return name.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          children: [
            const SizedBox(height: 27),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onPrimary,
                    size: 25,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: Text(
                    widget.gradeSheet.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.add, size: 30, color: colorScheme.onPrimary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChooseStudentScreen(
                          gradeSheetId: widget.gradeSheet.id,
                        ),
                      ),
                    );
                  },
                ),
                OptionsItem(
                  iconKey: Key("${widget.gradeSheet.id}-options"),
                  options: [
                    OptionTile(
                      optionKey: Key("${widget.gradeSheet.id}-delete"),
                      label: 'Delete Grade Sheet',
                      icon: Icons.delete,
                      onTap: () async {
                        var result = await showCustomDialog(
                          context: context,
                          title:
                              "Are you sure you want to delete this grade sheet?",
                          message: "This action cannot be undone.",
                          confirmText: "Delete",
                        );

                        if (result == null || !result.$1) return;

                        await GetIt.I<GradeSheetService>().deleteGradeSheet(
                          widget.gradeSheet.id,
                        );

                        if (!context.mounted) return;
                        context.read<GradeSheetCubit>().removeGradeSheet(
                          widget.gradeSheet.id,
                        );

                        Navigator.pop(context);
                      },
                    ),
                    OptionTile(
                      optionKey: Key("${widget.gradeSheet.id}-update"),
                      label: 'Update Visibility',
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        var liveSheet = context
                            .read<GradeSheetCubit>()
                            .state
                            .firstWhere((s) => s.id == widget.gradeSheet.id);

                        var result = await showCustomDialog(
                          context: context,
                          title: "Change Visibility",
                          message:
                              "Choose whether this grade is visible to the student.",
                          confirmText: "Update",
                          hasCheckbox: true,
                          initialCheckboxValue: liveSheet.visible,
                        );

                        if (result == null) return;
                        var (confirmed, newVisibility) = result;
                        if (!confirmed) return;

                        await GetIt.I<GradeSheetService>()
                            .updateGradeSheetVisibility(
                              widget.gradeSheet.id,
                              newVisibility,
                            );

                        widget.onUpdatedVisibility(newVisibility);
                      },
                    ),
                    OptionTile(
                      optionKey: Key("${widget.gradeSheet.id}-download"),
                      label: 'Download as CSV',
                      icon: Icons.download,
                      onTap: () async {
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

                        if (result == null) return;
                        var (confirmed, _) = result;
                        if (!confirmed) return;

                        var fileName = nameController.text.trim();
                        if (fileName.isEmpty) return;

                        var rows = [
                          ["Student Name", "Grade"],
                        ];

                        for (var r in records) {
                          rows.add([
                            if(context.mounted) context.read<StudentCubit>().getStudentById(r.studentId)!.name.toLowerCase(),

                            r.grade,
                          ]);
                        }

                        await GetIt.I<DownloadCsvService>().downloadCSV(
                          fileName,
                          rows,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: searchController,
              onChanged: (v) => setState(() => searchQuery = v),
              decoration: InputDecoration(
                filled: true,
                fillColor: colorScheme.surfaceContainer.withAlpha(30),
                hintText: "Search by student name",
                hintStyle: TextStyle(
                  color: colorScheme.onPrimary.withAlpha(100),
                ),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchRecords,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (loading)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              "No students available.",
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else if (errorMessage != null)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else if (filtered.isEmpty)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              "No students available.",
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        Column(
                          children: filtered
                              .map(
                                (record) => RecordBody(
                                  sheetId: widget.gradeSheet.id,
                                  record: record,
                                  students: students,
                                  onDelete: () {
                                    context
                                        .read<GradeSheetRecordCubit>()
                                        .deleteStudentRecord(record.id);
                                  },
                                  onUpdate: (updatedRecord) {
                                    context
                                        .read<GradeSheetRecordCubit>()
                                        .updateStudentRecord(updatedRecord);
                                  },
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
