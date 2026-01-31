import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/add_student_screen.dart';

class StudentsHeader extends StatelessWidget {
  const StudentsHeader({super.key});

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
            color: Theme.of(context).colorScheme.onPrimary,
            size: 25,
          ),
        ),
        Text(
          'Students',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 32,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddStudentScreen()),
            );
          },
        ),
      ],
    );
  }
}
