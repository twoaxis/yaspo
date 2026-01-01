import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/add_staff_screen.dart';

class StaffHeader extends StatelessWidget {
  const StaffHeader({super.key, required this.addStaff});
  final Function addStaff;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: colorScheme.onPrimary,
          ),
        ),
        Text(
          'Staff',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimary,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 30,
            color: colorScheme.onPrimary,
          ),
          onPressed: () async {
            var newStaff = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddStaffScreen(),
              ),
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
