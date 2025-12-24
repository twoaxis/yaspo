import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/add_student_grade.dart';
import 'package:yaspo_staff/ui/common/custom_padding.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/values/spaces.dart';

class ChooseStudentScreen extends StatelessWidget {
  const ChooseStudentScreen({super.key, required this.gradeSheetId});

  final String gradeSheetId;

  @override
  Widget build(BuildContext context) {
    final students = context.read<StudentCubit>().state;
    final grades = context.read<GradeSheetRecordCubit>().state;
    final gradedStudentIds = grades.map((r) => r.studentId).toSet();
    final availableStudents = students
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
                          child: const Center(
                            child: EmptyMessage(
                              text: 'All students already have grades.',
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: List.generate(availableStudents.length, (
                          index,
                        ) {
                          final student = availableStudents[index];
                          return CustomPadding(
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
