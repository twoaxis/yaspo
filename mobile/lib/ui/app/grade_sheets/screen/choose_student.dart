import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/screen/add_student_grade.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ChooseStudentScreen extends StatelessWidget {
  const ChooseStudentScreen({super.key, required this.gradeSheetId});

  final String gradeSheetId;

  @override
  Widget build(BuildContext context) {
    var students = context.read<StudentCubit>().state;
    var grades = context.read<GradeSheetRecordCubit>().state;
    var gradedStudentIds = grades.map((r) => r.studentId).toSet();
    var availableStudents = students
        .where((s) => !gradedStudentIds.contains(s.id))
        .toList();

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
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: colorScheme.onPrimary,
                  ),
                ),
                Text(
                  'Choose a student',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: availableStudents.isEmpty
                    ? Center(
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              "All students already have grades.",
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: List.generate(availableStudents.length, (
                          index,
                        ) {
                          var student = availableStudents[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: verticalSpacing),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddStudentGradeScreen(
                                      gradeSheetId: gradeSheetId,
                                      studentId: student.id,
                                      studentName: student.name,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Image.asset(
                                    "assets/images/profile_picture.png",
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      student.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
