import 'package:flutter/material.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/reset_password_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/update_info_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';

class ProfileManagementActions extends StatelessWidget {
  final bool isMe;
  final bool isFromMore;
  final bool isStudent;
  final Student? student;
  final Staff? staff;
  final Function? onUpdate;
  final Function(dynamic) onStateUpdate;

  const ProfileManagementActions({
    super.key,
    required this.isMe,
    required this.isFromMore,
    required this.isStudent,
    this.student,
    this.staff,
    this.onUpdate,
    required this.onStateUpdate,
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
                  builder:
                      (context) =>
                          UpdateInfoScreen(student: student, staff: staff),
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
                  builder:
                      (context) =>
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
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
