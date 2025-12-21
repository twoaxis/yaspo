import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/staff_service.dart';
import 'package:yaspo_staff/model/staff/staff.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/staff/screens/update_staff_screen.dart';
import 'package:yaspo_staff/ui/common/options/option_tile.dart';
import 'package:yaspo_staff/ui/common/options/options_item.dart';

class StaffBody extends StatelessWidget {
  const StaffBody({super.key, required this.staff, required this.onDelete});

  final Staff staff;
  final VoidCallback onDelete;


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              child: Image.asset(
                "assets/images/profile_picture.png",
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                staff.name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
            OptionsItem(
              iconKey: Key("${staff.id}-options"),
              options: [
                OptionTile(
                  optionKey: Key("${staff.id}-delete"),
                  label: 'Delete Staff',
                  icon: Icons.delete,
                  onTap: () async {
                    final navigator = Navigator.of(
                      context,
                      rootNavigator: true,
                    );

                    final confirm = await showDialog<bool>(
                      context: navigator.context,
                      builder: (_) => AlertDialog(
                        title: Text("Delete Staff"),
                        content: Text(
                          "Are you sure you want to delete this Staff",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              navigator.pop(false);
                              navigator.pop();
                            },
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              navigator.pop(true);
                              navigator.pop();
                            },
                            child: Text("Delete"),
                          ),
                        ],
                      ),
                    );
                    if (confirm != true) return;
                    try {
                      await GetIt.I<StaffService>().deleteStaff(
                        id: staff.id,
                      );
                      onDelete();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Delete Staff completed'),
                            backgroundColor: colorScheme.tertiary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to complete Delete Staff',
                            ),
                            backgroundColor: colorScheme.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                ),
                OptionTile(
                  optionKey: Key("${staff.id}-update"),
                  label: 'Update Staff',
                  icon: Icons.edit_outlined,
                  onTap: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateStaffScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
