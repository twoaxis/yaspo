import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/add_grade_sheet.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/grade_sheets_records.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/widget/sheet_item.dart';
import 'package:yaspo_staff/values/spaces.dart';

class GradeSheets extends StatelessWidget {
  GradeSheets({super.key});

  final List<String> sheets = [
    'Grade sheet 1',
    'Math – Quiz 2 Grades',
    'Math – Assignment 2 Grades',
    'Grade sheet 4',
    'Grade sheet 5',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 27),

            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onPrimary,
                    size: 25,
                  ),
                ),
                Text(
                  'Grade Sheets',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const Spacer(),

                IconButton(
                  icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddGradeSheetScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 27),
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: List.generate(
                    sheets.length,
                        (index) => SheetItem(
                      text: sheets[index],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                GradeSheetRecord(text: sheets[index]),
                          ),
                        );
                      },
                    ),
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
