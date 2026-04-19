import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/model/user/user.dart';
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
    if (isMe && !isFromMore) {
      return Column(
        children: [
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
      );
    }

    if (!isMe) {
      return Column(
        children: [
          const SizedBox(height: 35),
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
          if (!isStudent && staff != null) ...[
            const SizedBox(height: 15),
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

    return const SizedBox.shrink();
  }

  Future<void> _showAssignClassesDialog(BuildContext context) async {
    try {
      var classService = GetIt.I<ClassService>();
      var staffService = GetIt.I<StaffService>();

      var allClasses = await classService.getClasses();
      var currentAssignedIds = staff!.assignedClassIds;

      if (!context.mounted) return;

      List<String>? selectedIds = await showDialog<List<String>>(
        context: context,
        builder: (context) => _ClassSelectionDialog(
          allClasses: allClasses,
          initialSelectedIds: currentAssignedIds,
        ),
      );

      if (selectedIds != null) {
        await staffService.assignClasses(staff!.id, selectedIds);

        if (!context.mounted) return;

        showTimedModalNotice(
          context: context,
          text: 'Classes assigned successfully',
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          duration: const Duration(seconds: 2),
          onComplete: (bool dismissedManually) {},
        );

        if (isMe) {
          var userCubit = context.read<UserCubit>();
          var currentUser = userCubit.state;
          if (currentUser != null) {
            userCubit.setUserModel(
              User(
                tenant: currentUser.tenant,
                name: currentUser.name,
                email: currentUser.email,
                type: currentUser.type,
                id: currentUser.id,
                permissions: currentUser.permissions,
                assignedClassIds: selectedIds,
              ),
            );
          }
        }

        onStateUpdate(
          Staff(
            id: staff!.id,
            name: staff!.name,
            email: staff!.email,
            permissions: staff!.permissions,
            createdAt: staff!.createdAt,
            assignedClassIds: selectedIds,
          ),
        );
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
    return AlertDialog(
      title: const Text('Assign Classes'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.allClasses.length,
          itemBuilder: (context, index) {
            var cls = widget.allClasses[index];
            var isSelected = _selectedIds.contains(cls.id);
            return CheckboxListTile(
              title: Text(cls.name),
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedIds.add(cls.id);
                  } else {
                    _selectedIds.remove(cls.id);
                  }
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _selectedIds),
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
