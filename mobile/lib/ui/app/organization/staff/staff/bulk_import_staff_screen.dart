import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:path/path.dart' as p;

class BulkImportStaffScreen extends StatefulWidget {
  const BulkImportStaffScreen({super.key});

  @override
  State<BulkImportStaffScreen> createState() => _BulkImportStaffScreenState();
}

class _BulkImportStaffScreenState extends State<BulkImportStaffScreen> {
  List<List<dynamic>> fileData = [];
  String? filePath;
  List<String> headers = [];

  String? selectedNameHeader;
  String? selectedEmailHeader;
  String? selectedPasswordHeader;
  String? selectedPermissionsHeader;
  bool autoGeneratePassword = true;
  bool sendInstructions = true;
  bool _loading = false;

  Set<Permission> defaultPermissions = {Permission.EDUCATOR};

  Future<void> _pickCsvFile() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['csv', 'xls', 'xlsx'],
    );

    List<List<dynamic>> fields = [];

    if (result != null) {
      filePath = result.files.single.path;
      String extension = p.extension(filePath!);
      File file = File(filePath!);

      if (!mounted) return;

      if (file.lengthSync() > 0) {
        if (extension == '.csv') {
          Stream<List<int>> input = File(filePath!).openRead();
          var csvString = await input.transform(utf8.decoder).join();
          fields = csv.decode(csvString);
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

  Future<void> bulkImportStaff() async {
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
      int? permissionsIndex = selectedPermissionsHeader == null
          ? null
          : headers.indexOf(selectedPermissionsHeader!);

      List<Map<String, dynamic>> organizedStaffList = [];

      for (int i = 1; i < fileData.length; i++) {
        var row = fileData[i];

        if (row.isEmpty ||
            row.length <= nameIndex ||
            row.length <= emailIndex) {
          continue;
        }

        List<String> permissions =
            defaultPermissions.map((e) => e.name).toList();

        if (permissionsIndex != null && row.length > permissionsIndex) {
          String rowPermsRaw = row[permissionsIndex].toString();
          if (rowPermsRaw.isNotEmpty) {
            List<String> rowPerms = rowPermsRaw
                .split(',')
                .map((e) => e.trim().toUpperCase())
                .toList();
            List<String> validPerms = rowPerms
                .where((p) => Permission.values.any((v) => v.name == p))
                .toList();
            if (validPerms.isNotEmpty) {
              permissions = validPerms;
            }
          }
        }

        Map<String, dynamic> staffData = {
          'name': row[nameIndex].toString().trim(),
          'email': row[emailIndex].toString().trim(),
          'autogenerate_password': autoGeneratePassword,
          'send_instructions': sendInstructions,
          'permissions': permissions,
        };

        if (!autoGeneratePassword &&
            passwordIndex != null &&
            row.length > passwordIndex) {
          staffData['password'] = row[passwordIndex].toString().trim();
        }

        organizedStaffList.add(staffData);
      }

      List<String> newStaffIds = await GetIt.I<StaffService>()
          .bulkImportStaff(organizedStaffList);

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        text: 'Staff members were imported successfully.',
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        duration: const Duration(seconds: 2),
        onComplete: (_) {
          if (mounted) Navigator.pop(context, true);
        },
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'bulk_import_staff',
        parameters: {'status': 'success'},
      );
    } on EmailAlreadyExist {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Import failed. One or more emails already exist.',
        onComplete: (_) {},
      );
    } catch (e) {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Import failed. Please try again.',
        onComplete: (_) {},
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
                    'Import Staff',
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
                  onPressed: _loading ? () {} : bulkImportStaff,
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
            'Bulk Import Staff',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Upload a CSV or Excel file containing staff data',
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 25),
          Text(
            'Map Data Columns',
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
          buildDropdownMenu(
            label: 'Permissions Column (Optional)',
            onSelected: (value) {
              selectedPermissionsHeader = value;
            },
          ),
          SizedBox(height: 16),
          Text(
            'Default Permissions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          ...Permission.values.map((p) {
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: Theme.of(context).colorScheme.primary,
              title: Text(p.name.replaceAll('_', ' ')),
              value: defaultPermissions.contains(p),
              onChanged: (val) {
                setState(() {
                  if (val!) {
                    defaultPermissions.add(p);
                  } else {
                    defaultPermissions.remove(p);
                  }
                });
              },
            );
          }),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Theme.of(context).colorScheme.primary,
            title: Text("Autogenerate a password"),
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
            title: Text("Send user instructions via email"),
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
