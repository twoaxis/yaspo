import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class StaffClassWidget extends StatelessWidget {
  const StaffClassWidget({
    super.key,
    required this.cls,
    required this.onDeleted,
    required this.onUpdated,
    this.isAssigned = false,
  });

  final ClassModel cls;
  final VoidCallback onDeleted;
  final Function(ClassModel updatedCls) onUpdated;
  final bool isAssigned;

  Future<void> _updateClass(BuildContext context) async {
    var controller = TextEditingController(text: cls.name);
    var result = await showCustomDialog(
      context: context,
      title: 'Update Class Name',
      message: 'Enter the new name for this class.',
      confirmText: 'Update',
      hasInput: true,
      controller: controller,
      hintText: 'e.g. Science 101',
    );

    if (!context.mounted) return;
    if (result == null || !result.$1) return;

    var newName = controller.text.trim();
    if (newName.isEmpty || newName == cls.name) return;

    try {
      await GetIt.I<ClassService>().updateClass(cls.id, newName);

      await GetIt.I<AnalyticsService>().trackEvent(
        'update_class',
        parameters: {
          'status': 'success',
          'class_id': cls.id,
          'old_name': cls.name,
          'new_name': newName,
        },
      );

      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Class updated successfully',
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          duration: const Duration(seconds: 2),
          onComplete: (_) {},
        );
        onUpdated(ClassModel(id: cls.id, name: newName));
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'update_class',
        parameters: {'status': 'failed', 'class_id': cls.id},
      );

      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Failed to update class',
          icon: Icons.error_outline,
          iconColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
          onComplete: (_) {},
        );
      }
    }
  }

  Future<void> _deleteClass(BuildContext context) async {
    var confirm = await showCustomDialog(
      context: context,
      title: 'Delete class',
      message:
          'Are you sure you want to delete ${cls.name}? This action cannot be undone.',
      confirmText: 'Delete',
    );

    if (!context.mounted) return;
    if (confirm == null || !confirm.$1) return;

    try {
      await GetIt.I<ClassService>().deleteClass(cls.id);

      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_class',
        parameters: {'status': 'success', 'class_id': cls.id},
      );
      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Class deleted successfully',
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          duration: const Duration(seconds: 2),
          onComplete: (_) {},
        );
        onDeleted();
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_class',
        parameters: {'status': 'failed', 'class_id': cls.id},
      );
      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Failed to delete class',
          icon: Icons.error_outline,
          iconColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
          onComplete: (_) {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          cls.name,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        trailing: BlocBuilder<UserCubit, User?>(
          builder: (context, user) {
            bool isSuperAdmin =
                user?.permissions.contains(Permission.MANAGE_STAFF) ?? false;
            bool isManager =
                user?.permissions.contains(Permission.MANAGE_CLASSES) ?? false;
            bool isEducator =
                user?.permissions.contains(Permission.EDUCATOR) ?? false;

            // Show options (Edit/Delete) if Super Admin, Manager, or assigned Educator
            if (isSuperAdmin || isManager || (isEducator && isAssigned)) {
              return OptionsItem(
                iconKey: Key("${cls.id}-options"),
                options: [
                  OptionTile(
                    optionKey: Key("${cls.id}-update"),
                    label: 'Update Class',
                    icon: Icons.edit_outlined,
                    onTap: () => _updateClass(context),
                  ),
                  OptionTile(
                    optionKey: Key("${cls.id}-delete"),
                    label: 'Delete Class',
                    icon: Icons.delete,
                    onTap: () => _deleteClass(context),
                  ),
                ],
              );
            }

            // Show lock icon if not assigned and not a super admin
            if (!isAssigned && !isSuperAdmin) {
              return Icon(
                Icons.lock_outline,
                color: Theme.of(context).colorScheme.outline,
                size: 20,
              );
            }

            return const Icon(Icons.chevron_right);
          },
        ),
        onTap: () {
          var user = context.read<UserCubit>().state;
          bool isSuperAdmin =
              user?.permissions.contains(Permission.MANAGE_STAFF) ?? false;

          // Block entry if not assigned and not a super admin
          if (!isAssigned && !isSuperAdmin) {
            showTimedModalNotice(
              context: context,
              text: 'You are not assigned to this class.',
              icon: Icons.lock_outline,
              iconColor: Theme.of(context).colorScheme.error,
              duration: const Duration(seconds: 2),
              onComplete: (_) {},
            );
            return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  StaffAppHost(classId: cls.id, className: cls.name),
            ),
          );
        },
      ),
    );
  }
}
