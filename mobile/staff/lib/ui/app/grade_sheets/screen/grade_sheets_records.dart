import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_staff/model/student/student.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/ui/common/message/error_message.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/choose_student.dart';
import 'package:yaspo_staff/values/spaces.dart';

class GradeSheetRecordScreen extends StatefulWidget {
  final String sheetId;
  final String sheetName;

  const GradeSheetRecordScreen({
    super.key,
    required this.sheetId,
    required this.sheetName,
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
      final records = await GetIt.I<GradeSheetService>().getRecords(
        gradeSheetId: widget.sheetId,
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

  String getStudentNameById(String studentId, List<Student> students) {
    final match = students.firstWhere(
      (s) => s.id == studentId,
      orElse: () => Student(id: "", name: "Unknown Student"),
    );
    return match.name;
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
                    widget.sheetName,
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
                        builder: (_) =>
                            ChooseStudentScreen(gradeSheetId: widget.sheetId),
                      ),
                    );
                  },
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.more_vert,
                    size: 30,
                    color: colorScheme.onPrimary,
                  ),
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
                              child: Row(
                                children: [
                                  Text(
                                    getStudentNameById(
                                      record.studentId,
                                      students,
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    record.grade,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  IconButton(
                                    onPressed: () {},
                                    icon: Icon(
                                      Icons.more_vert,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                ],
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
