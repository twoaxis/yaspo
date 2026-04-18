import 'package:flutter/material.dart';

class StudentAssignmentHeader extends StatelessWidget {
  const StudentAssignmentHeader({super.key, this.classId = 'single'});
  final String classId;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Assignments',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
