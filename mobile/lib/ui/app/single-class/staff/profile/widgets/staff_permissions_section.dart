import 'package:flutter/material.dart';
import 'package:yaspo_mobile/enums/permission.dart';

class StaffPermissionsSection extends StatelessWidget {
  final Set<Permission> selectedPermissions;
  final Function(Permission, bool) onPermissionChanged;

  const StaffPermissionsSection({
    super.key,
    required this.selectedPermissions,
    required this.onPermissionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(
          color: Theme.of(context).colorScheme.outline,
          height: 3,
          thickness: 2.5,
        ),
        const SizedBox(height: 10),
        Text(
          'Staff Permissions',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        ...Permission.values.map((permission) {
          return CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            checkColor: Theme.of(context).colorScheme.surface,
            contentPadding: EdgeInsets.zero,
            title: Text(
              permission.name
                  .replaceAll('_', ' ')
                  .toLowerCase()
                  .split(' ')
                  .map((e) => e[0].toUpperCase() + e.substring(1))
                  .join(' '),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            value: selectedPermissions.contains(permission),
            onChanged: (v) => onPermissionChanged(permission, v ?? false),
          );
        }),
      ],
    );
  }
}
