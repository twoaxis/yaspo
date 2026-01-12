import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/update_staff_screen.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class StaffWidget extends StatelessWidget {
  const StaffWidget({
    super.key,
    required this.staff,
    required this.onDelete,
    required this.onUpdate,
  });

  final Staff staff;
  final VoidCallback onDelete;
  final Function onUpdate;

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
                    var confirm = await showCustomDialog(
                      context: context,
                      title: "Are you sure you want to delete this staff?",
                      message: "This action cannot be undone.",
                      confirmText: "Delete",
                    );
                    if (confirm == null || !confirm.$1) return;
                    try {
                      await GetIt.I<StaffService>().deleteStaff(staff.id);
                      onDelete();
                      if (context.mounted) {
                        showTimedModalNotice(
                          context: context,
                          duration: const Duration(seconds: 3),
                          icon: Icons.check_circle_outline,
                          iconColor: colorScheme.tertiary,
                          text: "Staff deleted successfully",
                          onComplete: (_) {},
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showTimedModalNotice(
                          context: context,
                          duration: const Duration(seconds: 3),
                          icon: Icons.error_outline_outlined,
                          iconColor: colorScheme.primary,
                          text: "Failed to delete staff",
                          onComplete: (_) {},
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
                    var updatedStaff = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateStaffScreen(staff: staff),
                      ),
                    );
                    if (updatedStaff != null && context.mounted) {
                      onUpdate(updatedStaff);
                    }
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
