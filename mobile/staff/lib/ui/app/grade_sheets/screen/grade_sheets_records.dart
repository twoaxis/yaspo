import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/download_csv_service.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/ui/common/message/error_message.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/choose_student.dart';
import 'package:yaspo_staff/ui/common/show_alert_dialog.dart';
import 'package:yaspo_staff/values/spaces.dart';
import 'package:yaspo_staff/util/student_helper.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/widget/record_body.dart';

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
  final nameFileController = TextEditingController();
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
      final records = await GetIt.I<GradeSheetService>().getRecords(
        gradeSheetId: widget.gradeSheet.id,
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
    final records = context.watch<GradeSheetRecordCubit>().state;
    final students = context.read<StudentCubit>().state;

    final filtered = records.where((r) {
      final name = getStudentNameById(r.studentId, students).toLowerCase();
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
                Builder(
                  builder: (BuildContext context) {
                    return PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        size: 30,
                        color: colorScheme.onPrimary,
                      ),
                      color: colorScheme.surface,
                      position: PopupMenuPosition.under,
                      onSelected: (value) async {
                        final liveSheet = context
                            .read<GradeSheetCubit>()
                            .state
                            .firstWhere((s) => s.id == widget.gradeSheet.id);

                        if (value == 'visible') {
                          final result = await showCustomDialog(
                            context: context,
                            title: "Change Visibility",
                            message:
                                "Choose whether this grade is visible to the student.",
                            confirmText: "Update",
                            hasCheckbox: true,
                            initialCheckboxValue: liveSheet.visible,
                          );

                          if (result == null) return;
                          final (confirmed, newVisibility) = result;
                          if (!confirmed) return;

                          try {
                            await GetIt.I<GradeSheetService>()
                                .updateGradeSheetVisibility(
                                  gradeSheetId: widget.gradeSheet.id,
                                  visible: newVisibility,
                                );
                            widget.onUpdatedVisibility(newVisibility);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Visibility updated successfully',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Failed to update visibility"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }

                        if (value == 'delete') {
                          if (!context.mounted) return;
                          final result = await showCustomDialog(
                            context: context,
                            title:
                                "Are you sure you want to delete this grade sheet?",
                            message: "This action cannot be undone.",
                            confirmText: "Delete",
                          );

                          if (result == null || !result.$1) return;

                          try {
                            await GetIt.I<GradeSheetService>().deleteGradeSheet(
                              gradeSheetId: widget.gradeSheet.id,
                            );

                            if (!context.mounted) return;
                            context
                                .read<GradeSheetCubit>()
                                .removeGradeSheet(widget.gradeSheet.id);
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Grade sheet deleted successfully',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Failed to delete grade sheet"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }

                        if (value == 'download') {
                          final nameController = TextEditingController();
                          if (!context.mounted) return;
                          final result = await showCustomDialog(
                            context: context,
                            title: "Download grades as CSV",
                            message: "Enter file name",
                            confirmText: "Download",
                            hasInput: true,
                            controller: nameController,
                            hintText: "Enter file name",
                          );

                          if (result == null) return;

                          final (confirmed, _) = result;
                          if (!confirmed) return;

                          final fileName = nameController.text.trim();
                          if (fileName.isEmpty && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("File name cannot be empty"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final rows = [
                            ["Student Name", "Grade"],
                            ...records.map((r) {
                              final name = getStudentNameById(r.studentId, students);
                              return [name, r.grade];
                            }),
                          ];

                          final csvService = GetIt.I<DownloadCsvService>();

                          try {
                            await csvService.downloadCSV(
                              fileName: fileName,
                              rows: rows,
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("File saved: $fileName.csv"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Failed to download file"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }

                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'visible',
                          child: Text(
                            'Update Visibility',
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'download',
                          child: Text(
                            'Download as CSV',
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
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
                  color: colorScheme.surfaceContainer.withAlpha(120),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.surfaceContainer.withAlpha(120),
                ),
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
                color: colorScheme.primary,
                backgroundColor: colorScheme.surface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (loading)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (errorMessage != null)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: ErrorMessage(text: errorMessage!),
                          ),
                        )
                      else if (filtered.isEmpty)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: const Center(
                            child: EmptyMessage(text: "No Students Found"),
                          ),
                        )
                      else
                        Column(
                          children: filtered.map((record) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 4,
                              ),
                              child: RecordBody(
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
                            );
                          }).toList(),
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
