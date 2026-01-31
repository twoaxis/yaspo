import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/add_grade_sheet_screen.dart';

class GradeSheetsHeader extends StatelessWidget {
  const GradeSheetsHeader({super.key});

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
          'Grade Sheets',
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
              MaterialPageRoute(builder: (_) => const AddGradeSheetScreen()),
            );
          },
        ),
      ],
    );
  }
}
