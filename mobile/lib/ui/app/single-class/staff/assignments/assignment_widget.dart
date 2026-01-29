import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class AssignmentWidget extends StatelessWidget {
  const AssignmentWidget({
    super.key,
    required this.title,
    required this.dueDate,
    this.isCompleted = false,
  });

  final String title;
  final DateTime dueDate;
  final bool isCompleted;

  String _calculateStatus() {
    if (isCompleted) {
      return 'Done';
    }
    var now = DateTime.now();
    var today = DateTime(now.year, now.month, now.day);
    var due = DateTime(dueDate.year, dueDate.month, dueDate.day);

    var difference = due.difference(today).inDays;
    if (difference < 0) {
      return 'Overdue';
    } else if (difference == 0) {
      return 'Due Today';
    } else if (difference < 7) {
      return 'Due in $difference ${difference == 1 ? 'day' : 'days'}';
    } else {
      var weeks = (difference / 7).floor();
      var remainingDays = difference % 7;
      if (remainingDays == 0) {
        return 'Due in $weeks ${weeks == 1 ? 'week' : 'weeks'}';
      } else {
        return 'Due in $weeks ${weeks == 1 ? 'week' : 'weeks'} $remainingDays ${remainingDays == 1 ? 'day' : 'days'}';
      }
    }
  }

  Color _getStatusColor() {
    if (isCompleted) {
      return Color(0xff116E36);
    }

    var now = DateTime.now();
    var today = DateTime(now.year, now.month, now.day);
    var due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    var difference = due.difference(today).inDays;

    if (difference < 0) {
      return Colors.red;
    } else if (difference < 7) {
      return colorScheme.primary;
    } else {
      return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    var statusText = _calculateStatus();
    var statusColor = _getStatusColor();

    return Container(
      margin: EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: 48,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),

        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
              ),
            ),
            SizedBox(width: 15),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
