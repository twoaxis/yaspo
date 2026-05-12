import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff/add_staff_screen.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff/bulk_import_staff_screen.dart';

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
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () async {
            var newStaff = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddStaffScreen()),
            );

            if (newStaff != null) {
              addStaff(newStaff);
            }
          },
        ),
        IconButton(
          icon: Icon(
            Icons.upload_file_outlined,
            size: 28,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () async {
            var imported = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BulkImportStaffScreen()),
            );

            if (imported == true) {
              addStaff(null); // Trigger reload if addStaff handles it or I should call fetchStaff
            }
          },
        ),
      ],
    );
  }
}
