import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/student/screens/add_student_screen.dart';
import 'package:yaspo_staff/ui/app/student/widget/student_body.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/ui/common/message/error_message.dart';
import 'package:yaspo_staff/values/spaces.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  bool loading = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      final data = await GetIt.I<StudentService>().getStudents();
      if (mounted) {
        context.read<StudentCubit>().setStudents(data);
      }
    } catch (_) {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentCubit>().state;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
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
                  'Students',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                  onPressed: () async {
                    final newStudent = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddStudentScreen(),
                      ),
                    );
                    if (newStudent != null && mounted) {
                      if (context.mounted) {
                        context.read<StudentCubit>().addStudent(newStudent);
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchStudents,
                color: colorScheme.primary,
                backgroundColor: colorScheme.surface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      loading
                          ? SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : error
                          ? SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: const Center(
                                child: ErrorMessage(
                                  text:
                                      'Failed to load students. Please try again.',
                                ),
                              ),
                            )
                          : students.isEmpty
                          ? SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: const Center(
                                child: EmptyMessage(
                                  text: 'No students available.',
                                ),
                              ),
                            )
                          : Column(
                              children: List.generate(students.length, (index) {
                                final student = students[index];
                                return Padding(
                                  key: ValueKey(student.id),
                                  padding: EdgeInsets.only(
                                    bottom: 18,
                                    top: index == 0 ? 8 : 0,
                                  ),
                                  child: StudentBody(
                                    student: student,
                                    onDelete: () {
                                      context
                                          .read<StudentCubit>()
                                          .deleteStudent(student.id);
                                    },
                                  ),
                                );
                              }),
                            ),
                    ],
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
