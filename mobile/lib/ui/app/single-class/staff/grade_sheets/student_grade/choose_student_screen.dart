import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/add_student_grade_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/choose_student_header.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ChooseStudentScreen extends StatefulWidget {
  const ChooseStudentScreen({
    super.key,
    required this.gradeSheetId,
    this.classId = 'single',
  });

  final String gradeSheetId;
  final String classId;

  @override
  State<ChooseStudentScreen> createState() => _ChooseStudentScreenState();
}

class _ChooseStudentScreenState extends State<ChooseStudentScreen> {
  final searchController = TextEditingController();
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              ChooseStudentHeader(),
              const SizedBox(height: 24),
              SizedBox(
                width: 385,
                height: 50,
                child: TextFormField(
                  controller: searchController,
                  onChanged: (v) => setState(() => searchQuery = v),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    hintText: "Filter Students",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                  ),
                  cursorColor: Theme.of(context).colorScheme.outline,
                ),
              ),
              const SizedBox(height: 23),
              Flexible(
                child: RefreshIndicator(
                  onRefresh: () async {},
                  color: Theme.of(context).colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: _buildContent(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    var students = context.watch<StudentCubit>().state;
    var records = context.watch<GradeSheetRecordCubit>().state;
    var gradedIds = records.map((r) => r.studentId).toSet();
    var availableStudents = students
        .where((s) => !gradedIds.contains(s.id))
        .toList();

    var filteredStudents = availableStudents
        .where((s) => s.name.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    if (students.isEmpty) {
      return _buildEmptyState('There are no students in this class.', context);
    }

    if (availableStudents.isEmpty) {
      return _buildEmptyState('All students already have grades.', context);
    }

    if (filteredStudents.isEmpty) {
      return _buildEmptyState('No students found.', context);
    }

    return Container(
      width: 385,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filteredStudents.length,
        separatorBuilder: (_, _) =>
            Divider(color: Theme.of(context).colorScheme.outline, height: 2),
        itemBuilder: (context, index) {
          var student = filteredStudents[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddStudentGradeScreen(
                    gradeSheetId: widget.gradeSheetId,
                    studentId: student.id,
                    studentName: student.name,
                    classId: widget.classId,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/profile_picture.png",
                    width: 48,
                    height: 48,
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
        },
      ),
    );
  }

  Widget _buildEmptyState(String message, BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.outline,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
