import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:path/path.dart' as p;

class BulkImportStudentsScreen extends StatefulWidget {
  const BulkImportStudentsScreen({super.key});

  @override
  State<BulkImportStudentsScreen> createState() =>
      _BulkImportStudentsScreenState();
}

List<List<dynamic>> fileData = [];
String? filePath;

class _BulkImportStudentsScreenState extends State<BulkImportStudentsScreen> {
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
                child: InkWell(
                  splashColor: Colors.transparent,
                  onTap: () async {
                    await _pickCsvFile();
                    log(fileData.toString());
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Bulk Import Students',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Upload a CSV or Excel file containing students data',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 10),
                      Icon(
                        Icons.upload_file_outlined,
                        size: 92,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
    }

    filePath = result!.files.single.path;
    String extension = p.extension(filePath!);

    if (extension == '.csv') {
      Stream<List<int>> input = File(filePath!).openRead();
      List<List<dynamic>> fields = await input
          .transform(utf8.decoder)
          .transform(const CsvToListConverter())
          .toList();

      setState(() {
        fileData = fields;
      });
    } else if (extension == '.xls' || extension == '.xlsx') {
      File file = File(filePath!);
      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);
      List<List<String>> fields = [];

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
      setState(() {
        fileData = fields;
      });
    }
  }
}
