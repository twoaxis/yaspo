import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:path/path.dart' as p;

class BulkImportGradesScreen extends StatefulWidget {
  final String gradeSheetId;
  final String classId;

  const BulkImportGradesScreen({
    super.key,
    required this.gradeSheetId,
    this.classId = 'single',
  });

  @override
  State<BulkImportGradesScreen> createState() => _BulkImportGradesScreenState();
}

class _BulkImportGradesScreenState extends State<BulkImportGradesScreen> {
  List<List<dynamic>> fileData = [];
  String? filePath;
  List<String> headers = [];

  String? selectedIdHeader;
  String? selectedGradeHeader;
  bool _loading = false;

  Future<void> _pickCsvFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['csv', 'xls', 'xlsx'],
    );

    if (!mounted) return;
    if (result == null) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'No CSV or Excel files were selected.',
        onComplete: (_) {},
      );
      return;
    }

    filePath = result.files.single.path;
    String extension = p.extension(filePath!);
    File file = File(filePath!);
    List<List<dynamic>> fields = [];

    if (file.lengthSync() == 0) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'The selected file is empty.',
        onComplete: (_) {},
      );
      return;
    }

    if (extension == '.csv') {
      Stream<List<int>> input = File(filePath!).openRead();
      fields = await input
          .transform(utf8.decoder)
          .transform(const CsvToListConverter())
          .toList();
    } else if (extension == '.xls' || extension == '.xlsx') {
      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows) {
          List<String> filteredRow = row
              .where((cell) => cell != null)
              .map((cell) => cell!.value.toString())
              .toList();
          if (filteredRow.isNotEmpty) {
            fields.add(filteredRow);
          }
        }
        break;
      }
    }

    if (fields.isEmpty || fields.length == 1) {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'The selected file has no data.',
        onComplete: (_) {},
      );
      return;
    }

    setState(() {
      fileData = fields;
      headers = fields.first.map((e) => e.toString()).toList();
    });
  }

  Future<void> bulkImportRecords() async {
    if (selectedIdHeader == null || selectedGradeHeader == null) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Please select both Student ID and Grade columns.',
        onComplete: (_) {},
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      int idIndex = headers.indexOf(selectedIdHeader!);
      int gradeIndex = headers.indexOf(selectedGradeHeader!);

      var validStudentIds = context
          .read<StudentCubit>()
          .state
          .map((s) => s.id)
          .toSet();

      var existingRecords = context
          .read<GradeSheetRecordCubit>()
          .state
          .map((r) => r.studentId)
          .toSet();

      List<Map<String, dynamic>> organizedRecordsList = [];

      for (int i = 1; i < fileData.length; i++) {
        var row = fileData[i];

        if (row.isEmpty || row.length <= idIndex || row.length <= gradeIndex) {
          continue;
        }

        String currentId = row[idIndex].toString().trim();

        if (!validStudentIds.contains(currentId)) {
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: Theme.of(context).colorScheme.primary,
            text: 'Student ID "$currentId" does not exist in this class.',
            onComplete: (_) {},
          );
          setState(() => _loading = false);
          await GetIt.I<AnalyticsService>().trackEvent(
            'bulk_import_student_record',
            parameters: {'status': 'failed', 'error': 'id_doesn\'t_exist'},
          );
          return;
        }

        if (existingRecords.contains(currentId)) {
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: Theme.of(context).colorScheme.primary,
            text: 'Import failed. One or more IDs already exists',
            onComplete: (_) {},
          );
          setState(() => _loading = false);
          await GetIt.I<AnalyticsService>().trackEvent(
            'bulk_import_student_record',
            parameters: {'status': 'failed', 'error': 'id_already_exists'},
          );
          return;
        }

        Map<String, dynamic> records = {
          'student_id': currentId,
          'grade': row[gradeIndex].toString().trim(),
        };

        organizedRecordsList.add(records);
      }

      List<String> newGradesIds = await GetIt.I<GradeSheetService>()
          .bulkImportRecords(
            widget.gradeSheetId,
            organizedRecordsList,
            widget.classId,
          );

      List<GradeSheetRecord> newRecordsList = [];
      for (int i = 0; i < newGradesIds.length; i++) {
        newRecordsList.add(
          GradeSheetRecord(
            id: newGradesIds[i],
            studentId: organizedRecordsList[i]['student_id'],
            grade: organizedRecordsList[i]['grade'],
          ),
        );
      }

      if (!mounted) return;
      context.read<GradeSheetRecordCubit>().bulkImportRecords(newRecordsList);

      showTimedModalNotice(
        context: context,
        text: 'Records were imported successfully.',
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        duration: const Duration(seconds: 2),
        onComplete: (_) {
          if (mounted) Navigator.pop(context);
        },
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_student_record',
        parameters: {'status': 'success'},
      );
    } on NotGradeSheetFound {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Import failed. Class is not found.',
        onComplete: (_) {},
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_student_record',
        parameters: {'status': 'failed', 'error': 'class_not_found'},
      );
    } catch (e) {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Import failed. Please recheck your data and try again.',
        onComplete: (_) {},
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_student_record',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Import Grade Records',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: headers.isEmpty
                    ? buildUploadView()
                    : buildHeaderMappingView(),
              ),
              if (headers.isNotEmpty)
                PrimaryButton(
                  text: _loading ? 'Importing...' : 'Import',
                  onPressed: _loading ? () {} : bulkImportRecords,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildUploadView() {
    return InkWell(
      splashColor: Colors.transparent,
      onTap: () async {
        await _pickCsvFile();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Bulk Import Grade Records',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Upload a CSV or Excel file containing grade records',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 10),
          Icon(
            Icons.upload_file_outlined,
            size: 92,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ],
      ),
    );
  }

  Widget buildHeaderMappingView() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 25),
          Text(
            'Map Data Columns',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          buildDropdownMenu(
            label: 'Student ID Column',
            currentValue: selectedIdHeader,
            onSelected: (value) {
              setState(() {
                selectedIdHeader = value;
              });
            },
          ),
          buildDropdownMenu(
            label: 'Grade Column',
            currentValue: selectedGradeHeader,
            onSelected: (value) {
              setState(() {
                selectedGradeHeader = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildDropdownMenu({
    required String label,
    required String? currentValue,
    required ValueChanged<String?> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 8),
          DropdownMenu<String>(
            initialSelection: currentValue,
            onSelected: onSelected,
            inputDecorationTheme: InputDecorationTheme(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  width: 2,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  width: 2,
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  width: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  width: 2,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            hintText: '-- Select Column --',
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: headers.map((header) {
              return DropdownMenuEntry<String>(value: header, label: header);
            }).toList(),
          ),
        ],
      ),
    );
  }
}
