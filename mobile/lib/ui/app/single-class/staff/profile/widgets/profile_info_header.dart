import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/edit_profile_screen.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';

class ProfileInfoHeader extends StatelessWidget {
  final String id;
  final String name;
  final String email;
  final String createdAt;
  final bool isStudent;
  final bool isMe;
  final bool isFromMore;
  final VoidCallback onDelete;
  final Function(dynamic) onStateUpdate;

  const ProfileInfoHeader({
    super.key,
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.isStudent,
    required this.isMe,
    required this.isFromMore,
    required this.onDelete,
    required this.onStateUpdate,
  });

  String _formatDate(String date) {
    if (date.isEmpty) return 'N/A';
    try {
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(date));
    } catch (_) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    var userState = context.watch<UserCubit>().state;
    var canEditSelf =
        userState?.permissions.contains(Permission.MANAGE_SELF_PROFILE) ??
        false;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                size: 25,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            if (isMe && isFromMore && canEditSelf)
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  size: 25,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(user: userState!),
                    ),
                  );
                  if (!context.mounted) return;
                  var updatedMe = context.read<UserCubit>().state;
                  if (updatedMe != null && updatedMe.id == id) {
                    onStateUpdate(
                      Staff(
                        id: updatedMe.id,
                        name: updatedMe.name,
                        email: updatedMe.email,
                        permissions: updatedMe.permissions,
                        createdAt: createdAt,
                      ),
                    );
                  }
                },
              ),
            if (!isFromMore) ...[
              if (!isMe)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_outlined,
                    size: 25,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  onPressed: () async {
                    var confirm = await showCustomDialog(
                      context: context,
                      title: "Delete ${isStudent ? "student" : "staff"}?",
                      message:
                          "Are you sure you want to delete $name? This action cannot be undone.",
                      confirmText: "Delete",
                    );
                    if (confirm == null || !confirm.$1) return;

                    try {
                      if (isStudent) {
                        await GetIt.I<StudentService>().deleteStudent(id);
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'remove_user',
                          parameters: {'type': 'student', 'status': 'success'},
                        );
                      } else {
                        await GetIt.I<StaffService>().deleteStaff(id);
                        await GetIt.I<AnalyticsService>().trackEvent(
                          'remove_user',
                          parameters: {'type': 'staff', 'status': 'success'},
                        );
                      }
                      if (context.mounted) {
                        showTimedModalNotice(
                          context: context,
                          duration: const Duration(seconds: 3),
                          icon: Icons.check_circle_outline,
                          iconColor: Theme.of(context).colorScheme.tertiary,
                          text:
                              "${isStudent ? "Student" : "Staff"} deleted successfully",
                          onComplete: (_) {
                            onDelete();
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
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
                )
              else
                IconButton(
                  onPressed: null,
                  icon: Icon(
                    Icons.delete_outline_outlined,
                    size: 25,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 30),
        ClipRRect(
          child: Image.asset(
            "assets/images/profile_picture.png",
            width: 100,
            height: 100,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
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
          "Added ${_formatDate(createdAt)}",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
