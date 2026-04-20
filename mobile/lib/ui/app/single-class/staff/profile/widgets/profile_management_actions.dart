import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/reset_password_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/update_info_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';

class ProfileManagementActions extends StatelessWidget {
  final bool isMe;
  final bool isFromMore;
  final bool isStudent;
  final Student? student;
  final Staff? staff;
  final Function? onUpdate;
  final Function(dynamic) onStateUpdate;
  final String classId;

  const ProfileManagementActions({
    super.key,
    required this.isMe,
    required this.isFromMore,
    required this.isStudent,
    this.student,
    this.staff,
    this.onUpdate,
    required this.onStateUpdate,
    this.classId = 'single',
  });

  @override
  Widget build(BuildContext context) {
    if (isFromMore) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const SizedBox(height: 35),
        if (!isMe) ...[
          PrimaryButton(
            text: "Update Info",
            onPressed: () async {
              var result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UpdateInfoScreen(
                    student: student,
                    staff: staff,
                    classId: classId,
                  ),
                ),
              );
              if (result != null) {
                onStateUpdate(result);
                if (onUpdate != null) {
                  onUpdate!(result);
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
                  builder: (context) => ResetPasswordScreen(
                    student: student,
                    staff: staff,
                    classId: classId,
                  ),
                ),
              );
            },
            style:
                ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  minimumSize: const Size(385, 50),
                ).copyWith(
                  overlayColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return Theme.of(context).colorScheme.surface.withAlpha(0);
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
          const SizedBox(height: 15),
        ],
        if (context.read<UserCubit>().state?.tenant?.type ==
                TenantType.ORGANIZATION &&
            (isStudent ||
                (staff?.permissions.contains(Permission.EDUCATOR) ??
                    false))) ...[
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
        ],
      ],
    );
  }

  Future<void> _showAssignClassesDialog(BuildContext context) async {
    try {
      var classService = GetIt.I<ClassService>();
      var allClasses = await classService.getClasses();

      List<String> currentAssignedIds;
      if (isStudent) {
        var studentClasses = await GetIt.I<StudentService>().getStudentClasses(
          student!.id,
        );
        currentAssignedIds = studentClasses.map((c) => c.id).toList();
      } else {
        var staffClasses = await GetIt.I<StaffService>().getStaffClasses(
          staff!.id,
        );
        currentAssignedIds = staffClasses.map((c) => c.id).toList();
      }

      if (!context.mounted) return;

      List<String>? selectedIds = await showDialog<List<String>>(
        context: context,
        builder: (context) => _ClassSelectionDialog(
          allClasses: allClasses,
          initialSelectedIds: currentAssignedIds,
        ),
      );

      if (selectedIds != null) {
        if (isStudent) {
          await GetIt.I<StudentService>().assignClassesToStudent(
            student!.id,
            selectedIds,
          );
        } else {
          await GetIt.I<StaffService>().assignClasses(staff!.id, selectedIds);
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

        if (context.mounted) {
          context.read<AssignedClassCubit>().setAssignedClasses(selectedIds);
        }

        if (isStudent) {
          onStateUpdate(
            Student(
              id: student!.id,
              name: student!.name,
              email: student!.email,
              createdAt: student!.createdAt,
            ),
          );
        } else {
          onStateUpdate(
            Staff(
              id: staff!.id,
              name: staff!.name,
              email: staff!.email,
              permissions: staff!.permissions,
              createdAt: staff!.createdAt,
            ),
          );
        }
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
}

class _ClassSelectionDialog extends StatefulWidget {
  final List<ClassModel> allClasses;
  final List<String> initialSelectedIds;

  const _ClassSelectionDialog({
    required this.allClasses,
    required this.initialSelectedIds,
  });

  @override
  State<_ClassSelectionDialog> createState() => _ClassSelectionDialogState();
}

class _ClassSelectionDialogState extends State<_ClassSelectionDialog> {
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List.from(widget.initialSelectedIds);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  'Assign Classes',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1C1E),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.allClasses.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    var cls = widget.allClasses[index];
                    var isSelected = _selectedIds.contains(cls.id);
                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedIds.remove(cls.id);
                          } else {
                            _selectedIds.add(cls.id);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withAlpha(12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.outline.withAlpha(51),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                cls.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(
                                          context,
                                        ).colorScheme.outline.withAlpha(76),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.check,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.transparent,
                                size: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.outline,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, _selectedIds),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
