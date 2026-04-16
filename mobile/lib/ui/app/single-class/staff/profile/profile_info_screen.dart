import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/reset_password_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/update_info_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ProfileInfoScreen extends StatefulWidget {
  final String? studentId;
  final Staff? staff;
  final VoidCallback onDelete;
  final Function? onUpdate;

  const ProfileInfoScreen({
    super.key,
    this.studentId,
    this.staff,
    required this.onDelete,
    this.onUpdate,
  }) : assert(studentId != null || staff != null);

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  Staff? _staff;

  @override
  void initState() {
    super.initState();
    _staff = widget.staff;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.studentId != null) {
      return BlocBuilder<StudentCubit, List<Student>>(
        builder: (context, students) {
          var student = context.read<StudentCubit>().getStudentById(
            widget.studentId!,
          );
          return _buildProfileView(
            context: context,
            id: student!.id,
            name: student.name,
            email: student.email,
            createdAt: student.createdAt,
            isStudent: true,
            student: student,
          );
        },
      );
    } else {
      return _buildProfileView(
        context: context,
        id: _staff!.id,
        name: _staff!.name,
        email: _staff!.email,
        createdAt: _staff!.createdAt,
        isStudent: false,
        staff: _staff,
      );
    }
  }

  Widget _buildProfileView({
    required BuildContext context,
    required String id,
    required String name,
    required String email,
    required String createdAt,
    required bool isStudent,
    Student? student,
    Staff? staff,
  }) {
    bool isMe = !isStudent && context.read<UserCubit>().state?.id == id;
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
                      color: (!isMe)
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    onPressed: (!isMe)
                        ? () async {
                            var confirm = await showCustomDialog(
                              context: context,
                              title:
                                  "Are you sure you want to delete this ${isStudent ? "student" : "staff"}?",
                              message: "This action cannot be undone.",
                              confirmText: "Delete",
                            );
                            if (confirm == null || !confirm.$1) return;

                            try {
                              if (isStudent) {
                                await GetIt.I<StudentService>().deleteStudent(
                                  id,
                                );
                                await GetIt.I<AnalyticsService>().trackEvent(
                                  'remove_user',
                                  parameters: {
                                    'type': 'student',
                                    'status': 'success',
                                  },
                                );
                              } else {
                                await GetIt.I<StaffService>().deleteStaff(id);
                                await GetIt.I<AnalyticsService>().trackEvent(
                                  'remove_user',
                                  parameters: {
                                    'type': 'staff',
                                    'status': 'success',
                                  },
                                );
                              }
                              widget.onDelete();
                            } catch (_) {
                              if (isStudent) {
                                await GetIt.I<AnalyticsService>().trackEvent(
                                  'remove_user',
                                  parameters: {
                                    'type': 'student',
                                    'status': 'failed',
                                  },
                                );
                              } else {
                                await GetIt.I<AnalyticsService>().trackEvent(
                                  'remove_user',
                                  parameters: {
                                    'type': 'staff',
                                    'status': 'failed',
                                  },
                                );
                              }
                              if (context.mounted) {
                                showTimedModalNotice(
                                  context: context,
                                  duration: const Duration(seconds: 3),
                                  icon: Icons.error_outline_outlined,
                                  iconColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,
                                  text: "An error has occurred",
                                  onComplete: (_) {},
                                );
                              }
                            }
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const CircleAvatar(
                radius: 100,
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage(
                  "assets/images/profile_picture.png",
                ),
              ),
              const SizedBox(height: 37),
              Text(
                name,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                email,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Added ${DateFormat('dd/MM/yyyy').format(DateTime.parse(createdAt))}",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (!isStudent && staff != null) ...[
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Permissions",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: staff.permissions
                        .map(
                          (p) => Chip(
                            label: Text(
                              p.name.replaceAll('_', ' '),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.outlineVariant,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              if (!isMe) ...[
                SizedBox(height: 35),
                PrimaryButton(
                  text: "Update Info",
                  onPressed: () async {
                    var result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            UpdateInfoScreen(student: student, staff: staff),
                      ),
                    );
                    if (result != null) {
                      if (result is Staff) {
                        setState(() {
                          _staff = result;
                        });
                        if (widget.onUpdate != null) {
                          widget.onUpdate!(result);
                        }
                      } else if (result is Student) {
                        if (widget.onUpdate != null) {
                          widget.onUpdate!(result);
                        }
                      }
                    }
                  },
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ResetPasswordScreen(student: student, staff: staff),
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
                        return Theme.of(
                          context,
                        ).colorScheme.surface.withAlpha(0);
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
                ),
              ],
              if (isMe) ...[
                const SizedBox(height: 35),
                Text(
                  "You cannot manage your own profile from here.",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
