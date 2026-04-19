import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/widgets/profile_info_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/widgets/profile_management_actions.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';

class ProfileInfoScreen extends StatefulWidget {
  final String? studentId;
  final Staff? staff;
  final VoidCallback onDelete;
  final Function? onUpdate;
  final bool isFromMore;
  final String classId;

  const ProfileInfoScreen({
    super.key,
    this.studentId,
    this.staff,
    required this.onDelete,
    this.onUpdate,
    this.isFromMore = false,
    this.classId = 'single',
  }) : assert(studentId != null || staff != null);

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  Student? _student;
  Staff? _staff;
  List<ClassModel> _assignedClasses = [];
  bool isStudent = false;
  bool loading = true;
  bool loadingClasses = false;

  @override
  void initState() {
    super.initState();
    isStudent = widget.studentId != null || widget.staff == null;
    if (widget.staff != null) {
      _staff = widget.staff;
      loading = false;
      _fetchAssignedClasses();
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
      _fetchAssignedClasses();
    } catch (_) {
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "An error has occurred",
        onComplete: (_) => Navigator.pop(context),
      );
    }
  }

  Future<void> _fetchAssignedClasses() async {
    setState(() => loadingClasses = true);
    try {
      List<ClassModel> classes = [];
      if (isStudent) {
        classes = await GetIt.I<StudentService>().getStudentClasses(_student!.id);
      } else {
        classes = await GetIt.I<StaffService>().getStaffClasses(_staff!.id);
      }
      if (mounted) {
        setState(() {
          _assignedClasses = classes;
          loadingClasses = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loadingClasses = false);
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
    bool isOrganization = context.read<UserCubit>().state?.tenant?.type == TenantType.ORGANIZATION;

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
                    _fetchAssignedClasses();
                  },
                ),
                if (!isStudent && staff != null) ...[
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
                if (isOrganization) ...[
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Classes (${_assignedClasses.length})",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (loadingClasses)
                    const SizedBox(
                      height: 50,
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_assignedClasses.isEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "No classes assigned.",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    Column(
                      children: _assignedClasses.map((c) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withValues(alpha: 0.1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.school_outlined,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  c.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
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
                    _fetchAssignedClasses();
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
