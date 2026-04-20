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
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            var user = context.read<UserCubit>().state;
            var isEducator = user?.permissions.contains(Permission.EDUCATOR) ?? false;

            if (!isEducator || !isAssigned) {
              showTimedModalNotice(
                context: context,
                text: !isEducator
                    ? 'Educator permission required.'
                    : 'You are not assigned to this class.',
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
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.school_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    cls.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                BlocBuilder<UserCubit, User?>(
                  builder: (context, user) {
                    bool isManager =
                        user?.permissions.contains(Permission.MANAGE_CLASSES) ??
                        false;
                    bool isEducator =
                        user?.permissions.contains(Permission.EDUCATOR) ??
                        false;

                    bool isLocked = !isAssigned || !isEducator;

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLocked)
                          Icon(
                            Icons.lock_outline,
                            color: Theme.of(context).colorScheme.outline,
                            size: 20,
                          ),
                        if (isManager) ...[
                          if (isLocked) const SizedBox(width: 8),
                          OptionsItem(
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
                          ),
                        ] else if (!isLocked)
                          Icon(
                            Icons.chevron_right,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.3),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
