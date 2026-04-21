import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';

class StaffClassesHeader extends StatelessWidget {
  const StaffClassesHeader({super.key, required this.onClassCreated});

  final VoidCallback onClassCreated;

  void openAddClassModal(BuildContext context) async {
    var controller = TextEditingController();
    var result = await showCustomDialog(
      context: context,
      title: 'Add a New Class',
      message: 'Please enter the name of the new class.',
      confirmText: 'Create',
      hasInput: true,
      controller: controller,
      hintText: 'e.g. Math 2025',
    );

    if (!context.mounted) return;
    if (result == null || !result.$1) return;

    var name = controller.text.trim();
    if (name.isEmpty) return;

    try {
      await GetIt.I<ClassService>().createClass(name);
      
      await GetIt.I<AnalyticsService>().trackEvent(
        'create_class',
        parameters: {'status': 'success', 'class_name': name},
      );

      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Class created successfully',
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          duration: const Duration(seconds: 2),
          onComplete: (_) {},
        );
        onClassCreated();
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'create_class',
        parameters: {'status': 'failed', 'class_name': name},
      );

      if (context.mounted) {
        showTimedModalNotice(
          context: context,
          text: 'Failed to create class',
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
    return BlocBuilder<UserCubit, User?>(
      builder: (context, user) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    user?.tenant?.name ?? 'Classes',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if ((user?.permissions.contains(Permission.MANAGE_STAFF) ??
                        false) ||
                    (user?.permissions.contains(Permission.MANAGE_CLASSES) ??
                        false))
                  IconButton(
                    icon: Icon(
                      Icons.add,
                      size: 32,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: () => openAddClassModal(context),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
