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
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/profile_info_header.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/profile_management_actions.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/assign_classes_dialog.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';

class ProfileInfoScreen extends StatefulWidget {
  final String? studentId;
  final Student? student;
  final Staff? staff;
  final VoidCallback onDelete;
  final Function? onUpdate;
  final bool isFromMore;

  const ProfileInfoScreen({
    super.key,
    this.studentId,
    this.student,
    this.staff,
    required this.onDelete,
    this.onUpdate,
    this.isFromMore = false,
  }) : assert(studentId != null || student != null || staff != null);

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
    isStudent =
        widget.studentId != null ||
        widget.student != null ||
        widget.staff == null;
    if (widget.staff != null) {
      _staff = widget.staff;
      loading = false;
      _fetchAssignedClasses();
    } else if (widget.student != null) {
      _student = widget.student;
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

  Future<void> _fetchAssignedClasses() async {
    setState(() => loadingClasses = true);
    try {
      List<ClassModel> classes = [];
      if (isStudent) {
        classes = await GetIt.I<StudentService>().getStudentClasses(
          _student!.id,
        );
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

  Future<void> _showAssignClassesDialog(BuildContext context) async {
    try {
      var classService = GetIt.I<ClassService>();
      var staffService = GetIt.I<StaffService>();
      var user = context.read<UserCubit>().state;
      if (user == null) return;

      bool isManager = user.permissions.contains(Permission.MANAGE_CLASSES);
      List<ClassModel> allClasses = [];

      if (isManager) {
        allClasses = await classService.getClasses();
      } else {
        allClasses = await staffService.getStaffClasses(user.id);
      }

      List<String> currentAssignedIds = _assignedClasses
          .map((c) => c.id)
          .toList();

      if (!context.mounted) return;

      List<String>? selectedIds = await showDialog<List<String>>(
        context: context,
        builder: (context) => ClassSelectionDialog(
          allClasses: allClasses,
          initialSelectedIds: currentAssignedIds,
        ),
      );

      if (selectedIds != null) {
        if (isStudent) {
          await GetIt.I<StudentService>().assignClassesToStudent(
            _student!.id,
            selectedIds,
          );
        } else {
          await GetIt.I<StaffService>().assignClasses(_staff!.id, selectedIds);
        }

        if (!context.mounted) return;

        showTimedModalNotice(
          context: context,
          text: 'Classes assigned successfully',
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          duration: const Duration(seconds: 2),
          onComplete: (bool dismissedManually) {},
        );

        context.read<AssignedClassCubit>().setAssignedClasses(selectedIds);
        _fetchAssignedClasses();
      }
    } catch (e) {
      if (!context.mounted) return;
      showTimedModalNotice(
        context: context,
        text: 'Failed to assign classes',
        icon: Icons.error_outline,
        iconColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 2),
        onComplete: (bool dismissedManually) {},
      );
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
                    _fetchAssignedClasses();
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: _assignedClasses.map((c) {
                        return Chip(
                          label: Text(
                            c.name,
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
                          side: BorderSide.none,
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 40),
                if (!widget.isFromMore &&
                    ((isStudent &&
                            (context
                                    .read<UserCubit>()
                                    .state
                                    ?.permissions
                                    .contains(Permission.EDUCATOR) ??
                                false)) ||
                        (!isStudent &&
                            (staff?.permissions.contains(Permission.EDUCATOR) ??
                                false))))
                  ElevatedButton(
                    onPressed: () => _showAssignClassesDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      minimumSize: const Size(385, 50),
                    ),
                    child: Text(
                      "Assign Classes",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ProfileManagementActions(
                  isMe: isMe,
                  isFromMore: widget.isFromMore,
                  isStudent: isStudent,
                  student: student,
                  staff: staff,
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
