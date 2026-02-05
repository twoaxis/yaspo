import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class StudentWidget extends StatelessWidget {
  final Student student;
  final VoidCallback onDelete;

  const StudentWidget({
    super.key,
    required this.student,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Image.asset(
                "assets/images/profile_picture.png",
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                student.name,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            OptionsItem(
              iconKey: Key("${student.id}-options"),
              options: [
                OptionTile(
                  optionKey: Key("${student.id}-delete"),
                  label: "Delete Student",
                  icon: Icons.delete,
                  onTap: () async {
                    var confirm = await showCustomDialog(
                      context: context,
                      title: "Are you sure you want to delete this student?",
                      message: "This action cannot be undone.",
                      confirmText: "Delete",
                    );
                    if (confirm == null || !confirm.$1) return;

                    try {
                      await GetIt.I<StudentService>().deleteStudent(student.id);
                      onDelete();
                    } catch (e) {
                      if (context.mounted) {
                        showTimedModalNotice(
                          context: context,
                          duration: Duration(seconds: 3),
                          icon: Icons.error_outline_outlined,
                          iconColor: Theme.of(context).colorScheme.primary,
                          text: "An error has occurred",
                          onComplete: (_) {},
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
