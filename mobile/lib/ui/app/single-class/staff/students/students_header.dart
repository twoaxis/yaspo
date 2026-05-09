import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/students/bulk_import_students_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/add_student_screen.dart';

class StudentsHeader extends StatelessWidget {
  const StudentsHeader({super.key, this.classId = 'single'});
  final String classId;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
            size: 25,
          ),
        ),
        Text(
          'Students',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.upload_file_outlined,
            size: 32,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BulkImportStudentsScreen()),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 32,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddStudentScreen()),
            );
          },
        ),
      ],
    );
  }
}
