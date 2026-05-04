import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:path/path.dart' as p;

class BulkImportStudentsScreen extends StatefulWidget {
  const BulkImportStudentsScreen({super.key});

  @override
  State<BulkImportStudentsScreen> createState() =>
      _BulkImportStudentsScreenState();
}

class _BulkImportStudentsScreenState extends State<BulkImportStudentsScreen> {
  List<List<dynamic>> fileData = [];
  String? filePath;
  List<String> headers = [];

  String? selectedNameHeader;
  String? selectedEmailHeader;
  String? selectedPasswordHeader;
  bool autoGeneratePassword = true;
  bool sendInstructions = true;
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

  Future<void> bulkImportStudents() async {
    if (selectedNameHeader == null || selectedEmailHeader == null) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Please select both Name and Email columns.',
        onComplete: (_) {},
      );
      return;
    }
    if (!autoGeneratePassword && selectedPasswordHeader == null) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Please select the Password column.',
        onComplete: (_) {},
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      int nameIndex = headers.indexOf(selectedNameHeader!);
      int emailIndex = headers.indexOf(selectedEmailHeader!);
      int? passwordIndex = autoGeneratePassword
          ? null
          : headers.indexOf(selectedPasswordHeader!);

      List<Map<String, dynamic>> organizedStudentsList = [];

      for (int i = 1; i < fileData.length; i++) {
        var row = fileData[i];

        if (row.isEmpty ||
            row.length <= nameIndex ||
            row.length <= emailIndex) {
          continue;
        }

        Map<String, dynamic> studentData = {
          'name': row[nameIndex].toString().trim(),
          'email': row[emailIndex].toString().trim(),
        };

        if (!autoGeneratePassword &&
            passwordIndex != null &&
            row.length > passwordIndex) {
          studentData['password'] = row[passwordIndex].toString().trim();
        }

        organizedStudentsList.add(studentData);
      }

      List<String> newStudentsIds = await GetIt.I<StudentService>()
          .bulkImportStudents(
            organizedStudentsList,
            autoGeneratePassword,
            sendInstructions,
          );

      List<Student> newStudentsList = [];
      for (int i = 0; i < newStudentsIds.length; i++) {
        newStudentsList.add(
          Student(
            id: newStudentsIds[i],
            name: organizedStudentsList[i]['name'],
            email: organizedStudentsList[i]['email'],
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      }

      if (!mounted) return;
      context.read<StudentCubit>().bulkImportStudents(newStudentsList);

      showTimedModalNotice(
        context: context,
        text: 'Students were imported successfully.',
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        duration: const Duration(seconds: 2),
        onComplete: (_) {
          if (mounted) Navigator.pop(context);
        },
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_students',
        parameters: {'status': 'success', 'tenant_type': 'organization'},
      );
    } on EmailAlreadyExist {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Import failed. One or more emails in your file already exist.',
        onComplete: (_) {},
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_students',
        parameters: {
          'status': 'failed',
          'error': 'email_exists',
          'tenant_type': 'organization',
        },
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
        'bulk_import_students',
        parameters: {
          'status': 'failed',
          'error': 'unknown_error',
          'tenant_type': 'organization',
        },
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
                    'Import Students',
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
                  onPressed: _loading ? () {} : bulkImportStudents,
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
            'Bulk Import Students',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Upload a CSV or Excel file containing students data',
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
            'Bulk Import Students',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          buildDropdownMenu(
            label: 'Name Column',
            onSelected: (value) {
              selectedNameHeader = value;
            },
          ),
          buildDropdownMenu(
            label: 'Email Column',
            onSelected: (value) {
              selectedEmailHeader = value;
            },
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Theme.of(context).colorScheme.primary,
            checkColor: Theme.of(context).colorScheme.surface,
            title: Text(
              "Autogenerate a password",
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
              ),
            ),
            value: autoGeneratePassword,
            onChanged: (value) {
              setState(() {
                autoGeneratePassword = value!;
                if (autoGeneratePassword) sendInstructions = true;
              });
            },
          ),
          if (!autoGeneratePassword)
            buildDropdownMenu(
              label: 'Password Column',
              onSelected: (value) {
                selectedPasswordHeader = value;
              },
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Theme.of(context).colorScheme.primary,
            checkColor: Theme.of(context).colorScheme.surface,
            title: Text(
              "Send user instructions on how to login.",
              style: TextStyle(
                color: autoGeneratePassword
                    ? Theme.of(context).colorScheme.onSurfaceVariant
                    : Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
              ),
            ),
            value: sendInstructions,
            onChanged: autoGeneratePassword
                ? null
                : (v) => setState(() => sendInstructions = v!),
          ),
        ],
      ),
    );
  }

  Widget buildDropdownMenu({
    required String label,
    required ValueChanged onSelected,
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
          DropdownMenu(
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
              return DropdownMenuEntry(value: header, label: header);
            }).toList(),
          ),
        ],
      ),
    );
  }
}
