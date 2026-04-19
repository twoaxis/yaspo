import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/record_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/record_widget.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class GradeSheetRecordScreen extends StatefulWidget {
  final GradeSheet gradeSheet;
  final Function(bool newVisibility) onUpdatedVisibility;
  final String classId;

  const GradeSheetRecordScreen({
    super.key,
    required this.gradeSheet,
    required this.onUpdatedVisibility,
    this.classId = 'single',
  });

  @override
  State<GradeSheetRecordScreen> createState() => _GradeSheetRecordScreenState();
}

class _GradeSheetRecordScreenState extends State<GradeSheetRecordScreen> {
  bool loading = false;
  bool error = false;
  String searchQuery = '';
  String? errorMessage;
  final searchController = TextEditingController();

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
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_records',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        context.read<GradeSheetRecordCubit>().setGradeSheetRecords(records);
      }
    } on NotGradeSheetFound {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_records',
        parameters: {'status': 'failed', 'error': 'grade_sheet_not_found'},
      );
      setState(() {
        error = true;
        errorMessage = "This grade sheet does not exist.";
      });
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_records',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
      );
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RecordHeader(
                gradeSheet: widget.gradeSheet,
                onUpdatedVisibility: widget.onUpdatedVisibility,
                classId: widget.classId,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 385,
                height: 50,
                child: TextFormField(
                  controller: searchController,
                  onChanged: (v) => setState(() => searchQuery = v),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    hintText: "Filter Students",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                  ),
                  cursorColor: Theme.of(context).colorScheme.outline,
                ),
              ),

              const SizedBox(height: 24),
              Flexible(
                child: RefreshIndicator(
                  onRefresh: fetchRecords,
                  color: Theme.of(context).colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    var records = context.watch<GradeSheetRecordCubit>().state;
    var filtered = records.where((r) {
      var student = context.read<StudentCubit>().getStudentById(r.studentId);
      if (student == null) return false;
      return student.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    if (loading && records.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if ((error || filtered.isEmpty) && !loading) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Text(
                errorMessage ?? "No students available.",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.outline,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 385,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filtered.length,
        separatorBuilder: (_, _) =>
            Divider(color: Theme.of(context).colorScheme.outline, height: 2),
        itemBuilder: (context, index) {
          var record = filtered[index];
          return RecordWidget(
            sheetId: widget.gradeSheet.id,
            record: record,
            classId: widget.classId,
            students: context.read<StudentCubit>().state,
            onDelete: () {
              context.read<GradeSheetRecordCubit>().deleteStudentRecord(
                record.id,
              );
            },
            onUpdate: (updatedRecord) {
              context.read<GradeSheetRecordCubit>().updateStudentRecord(
                updatedRecord,
              );
            },
          );
        },
      ),
    );
  }
}
