import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/update_assignment_screen.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class AssignmentWidget extends StatelessWidget {
  const AssignmentWidget({
    super.key,
    required this.assignment,
    required this.onDelete,
    required this.onUpdate,
    this.classId = 'single',
  });

  final Assignment assignment;
  final VoidCallback onDelete;
  final Function onUpdate;
  final String classId;

  DateTime _parseDueDate() {
    try {
      return DateTime.parse(assignment.dueDate);
    } catch (_) {
      return DateFormat('dd/MM/yyyy').parse(assignment.dueDate.trim());
    }
  }

  String _calculateStatus() {
    var due = _parseDueDate();
    var now = DateTime.now();
    var diff = due.difference(now).inDays;
    if (diff <= 0) return 'Done';
    if (diff < 7) {
      return 'Due in $diff ${diff == 1 ? 'day' : 'days'}';
    }
    var weeks = (diff / 7).ceil();
    return 'Due in $weeks ${weeks == 1 ? 'week' : 'weeks'}';
  }

  Color _getStatusColor(BuildContext context) {
    var diff = _parseDueDate().difference(DateTime.now()).inDays;
    if (diff <= 0) return Theme.of(context).colorScheme.tertiary;
    if (diff < 7) return Theme.of(context).colorScheme.primary;
    return Theme.of(context).colorScheme.onSurface;
  }

  @override
  Widget build(BuildContext context) {
    var statusText = _calculateStatus();
    var statusColor = _getStatusColor(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                assignment.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                BlocBuilder<UserCubit, User?>(
                  builder: (context, user) {
                    if (user == null) return const SizedBox.shrink();
                    if (!user.permissions.contains(Permission.EDUCATOR)) {
                      return const SizedBox.shrink();
                    }
                    return OptionsItem(
                      iconKey: Key('${assignment.id}-options'),
                      options: [
                        OptionTile(
                          optionKey: Key('${assignment.id}-delete'),
                          label: 'Delete Assignment',
                          icon: Icons.delete,
                          onTap: () async {
                            var confirm = await showCustomDialog(
                              context: context,
                              title:
                                  'Are you sure you want to delete this assignment?',
                              message: 'This action cannot be undone.',
                              confirmText: 'Delete',
                            );
                            if (confirm == null || !confirm.$1) return;
                            try {
                              await GetIt.I<AssignmentService>().deleteAssignment(
                                assignment.id,
                                classId,
                              );
                              onDelete();
                              await GetIt.I<AnalyticsService>().trackEvent(
                                'delete_assignment',
                                parameters: {'status': 'success'},
                              );
                              if (context.mounted) {
                                showTimedModalNotice(
                                  context: context,
                                  duration: const Duration(seconds: 3),
                                  icon: Icons.check_circle_outline,
                                  iconColor: Theme.of(context).colorScheme.tertiary,
                                  text: 'Assignment deleted successfully',
                                  onComplete: (_) {},
                                );
                              }
                            } catch (_) {
                              await GetIt.I<AnalyticsService>().trackEvent(
                                'delete_assignment',
                                parameters: {'status': 'failed'},
                              );
                              if (context.mounted) {
                                showTimedModalNotice(
                                  context: context,
                                  duration: const Duration(seconds: 3),
                                  icon: Icons.error_outline_outlined,
                                  iconColor: Theme.of(context).colorScheme.primary,
                                  text: 'Failed to delete assignment',
                                  onComplete: (_) {},
                                );
                              }
                            }
                          },
                        ),
                        OptionTile(
                          optionKey: Key("${assignment.id}-update"),
                          label: 'Update Assignment',
                          icon: Icons.edit_outlined,
                          onTap: () async {
                            var updateAssignment = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    UpdateAssignmentScreen(assignments: assignment, classId: classId),
                              ),
                            );
                            if (updateAssignment != null && context.mounted) {
                              onUpdate(updateAssignment);
                            }
                          },
                        ),
                      ],
                    );
                  },
                ),
                if (assignment.isPending)
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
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
