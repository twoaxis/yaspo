import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/widgets/profile_info_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/widgets/profile_management_actions.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ProfileInfoScreen extends StatefulWidget {
  final String? studentId;
  final Student? student;
  final Staff? staff;
  final VoidCallback onDelete;
  final Function? onUpdate;
  final bool isFromMore;
  final String classId;

  const ProfileInfoScreen({
    super.key,
    this.studentId,
    this.student,
    this.staff,
    required this.onDelete,
    this.onUpdate,
    this.isFromMore = false,
    this.classId = 'single',
  }) : assert(studentId != null || student != null || staff != null);

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  Student? _student;
  Staff? _staff;
  bool isStudent = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    isStudent =
        widget.studentId != null ||
        widget.student != null ||
        widget.staff == null;
    if (widget.staff != null) {
      _staff = widget.staff;
      loading = false;
    } else if (widget.student != null) {
      _student = widget.student;
      loading = false;
    } else {
      fetchStudent();
    }
  }

  Future<void> fetchStudent() async {
    try {
      var student = context.read<StudentCubit>().getStudentById(
        widget.studentId!,
      );
      if (student == null) {
        throw Exception("Student not found");
      }
      if (!mounted) return;
      setState(() {
        _student = student;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "An error has occurred",
          onComplete: (_) => Navigator.pop(context),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    return _buildProfileView(context);
  }

  Widget _buildProfileView(BuildContext context) {
    String id = isStudent ? _student!.id : _staff!.id;
    String name = isStudent ? _student!.name : _staff!.name;
    String email = isStudent ? _student!.email : _staff!.email;
    String createdAt = isStudent ? _student!.createdAt : _staff!.createdAt;
    Student? student = isStudent ? _student : null;
    Staff? staff = !isStudent ? _staff : null;

    bool isMe = !isStudent && context.read<UserCubit>().state?.id == id;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ProfileInfoHeader(
                  id: id,
                  name: name,
                  email: email,
                  createdAt: createdAt,
                  isStudent: isStudent,
                  isMe: isMe,
                  isFromMore: widget.isFromMore,
                  onDelete: widget.onDelete,
                  onStateUpdate: (updated) {
                    setState(() {
                      if (updated is Staff) {
                        _staff = updated;
                      } else if (updated is Student) {
                        _student = updated;
                      }
                    });
                  },
                ),
                if (!isStudent && staff != null && !widget.isFromMore) ...[
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Permissions",
                      style: TextStyle(
                        fontSize: 18,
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
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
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
                if (isMe && !widget.isFromMore) ...[
                  const SizedBox(height: 18),
                  Text(
                    "You cannot manage your own profile from here.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
                ProfileManagementActions(
                  isMe: isMe,
                  isFromMore: widget.isFromMore,
                  isStudent: isStudent,
                  student: student,
                  staff: staff,
                  classId: widget.classId,
                  onUpdate: widget.onUpdate,
                  onStateUpdate: (updated) {
                    setState(() {
                      if (updated is Staff) {
                        _staff = updated;
                      } else if (updated is Student) {
                        _student = updated;
                      }
                    });
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
