import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/profile_student/reset_password_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/profile_student/update_info_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ProfileInfoScreen extends StatelessWidget {
  final String studentId;
  final VoidCallback onDelete;

  const ProfileInfoScreen({
    super.key,
    required this.studentId,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentCubit, List<Student>>(
      builder: (context, students) {
        var student = context.read<StudentCubit>().getStudentById(studentId);

        if (student == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_outlined,
                          size: 25,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        onPressed: () async {
                          var confirm = await showCustomDialog(
                            context: context,
                            title: "Are you sure you want to delete this student?",
                            message: "This action cannot be undone.",
                            confirmText: "Delete",
                          );
                          if (confirm == null || !confirm.$1) return;

                          try {
                            await GetIt.I<StudentService>().deleteStudent(student!.id);
                            if (context.mounted) {
                            context.read<StudentCubit>().deleteStudent(student.id);
                            onDelete();
                              showTimedModalNotice(
                                context: context,
                                duration: const Duration(seconds: 3),
                                icon: Icons.check_circle_outline,
                                iconColor: Theme.of(context).colorScheme.tertiary,
                                text: "Students deleted successfully",
                                onComplete: (_) {},
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              showTimedModalNotice(
                                context: context,
                                duration: const Duration(seconds: 3),
                                icon: Icons.error_outline_outlined,
                                iconColor: Theme.of(context).colorScheme.primary,
                                text: "An error has occurred",
                                onComplete: (_) {},
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  CircleAvatar(
                    radius: 100,
                    backgroundColor: Colors.transparent,
                    backgroundImage: const AssetImage(
                      "assets/images/profile_picture.png",
                    ),
                  ),
                  const SizedBox(height: 37),
                  Text(
                    student!.name,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    student.email,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Added ${DateFormat('dd/MM/yyyy').format(DateTime.parse(student.createdAt))}",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 58),
                  PrimaryButton(
                    text: "Update Info",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              UpdateStudentScreen(student: student),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResetPasswordScreen(student: student),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outline,
                          width: 2,
                        ),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ).copyWith(
                      overlayColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.pressed)) {
                          return Theme.of(context).colorScheme.surface.withValues(alpha: 0.1);
                        }
                        return null;
                      }),
                    ),
                    child: Text(
                      "Reset Password",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
