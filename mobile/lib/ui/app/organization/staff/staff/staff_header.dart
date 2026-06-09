import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff/add_staff_screen.dart';

class StaffHeader extends StatelessWidget {
  const StaffHeader({super.key, required this.addStaff, required this.limitReached});
  final Function addStaff;
  final bool limitReached;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          'Staff',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 30,
            color: limitReached ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5) : Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: limitReached ? null : () async {
            var newStaff = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddStaffScreen()),
            );

            if (newStaff != null) {
              addStaff(newStaff);
            }
          },
        ),
      ],
    );
  }
}
