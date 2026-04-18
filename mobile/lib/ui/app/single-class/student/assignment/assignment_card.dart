import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_details_screen.dart';

class AssignmentCard extends StatelessWidget {
  final Assignment assignment;
  final String classId;

  const AssignmentCard({super.key, required this.assignment, this.classId = 'single'});

  DateTime _parseDueDate() {
    try {
      return DateTime.parse(assignment.dueDate);
    } catch (_) {
      // Fallback for different formats if necessary, or just return now
      // Assuming ISO 8601 from backend but sometimes it might be 'dd/MM/yyyy' based on other code
      try {
        return DateFormat('dd/MM/yyyy').parse(assignment.dueDate.trim());
      } catch (e) {
        return DateTime.now();
      }
    }
  }

  String _calculateStatus() {
    if (assignment.submitted) {
      return 'Turned In';
    }

    var due = _parseDueDate();
    var now = DateTime.now();
    var diff = due.difference(now).inDays;

    if (now.isAfter(due)) {
      return 'Overdue';
    }

    if (diff == 0) {
      return 'Due Today';
    }

    if (diff < 7) {
      return 'Due in $diff ${diff == 1 ? 'day' : 'days'}';
    }
    var weeks = (diff / 7).ceil();
    return 'Due in $weeks ${weeks == 1 ? 'week' : 'weeks'}';
  }

  Color _getStatusColor(BuildContext context) {
    if (assignment.submitted) {
      return Theme.of(context).colorScheme.tertiary; // Green-ish usually
    }

    var due = _parseDueDate();
    var now = DateTime.now();

    if (now.isAfter(due)) {
      return Theme.of(context).colorScheme.error;
    }

    var diff = due.difference(now).inDays;
    if (diff < 3) return Theme.of(context).colorScheme.error; // Urgency
    if (diff < 7) return Theme.of(context).colorScheme.primary;
    return Theme.of(context).colorScheme.onSurface;
  }

  @override
  Widget build(BuildContext context) {
    var statusText = _calculateStatus();
    var statusColor = _getStatusColor(context);

    return InkWell(
      onTap: () {
        var cubit = context.read<AssignmentCubit>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider.value(
              value: cubit,
              child: AssignmentDetailsScreen(assignment: assignment, classId: classId),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}
