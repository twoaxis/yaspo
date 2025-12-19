import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/model/student/student.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/custom_padding.dart';
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/ui/common/options/option_tile.dart';
import 'package:yaspo_staff/ui/common/options/options_item.dart';

class StudentBody extends StatelessWidget {
  final Student student;
  final VoidCallback onDelete;

  const StudentBody({super.key, required this.student, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return BorderedContainer(
      child: CustomPadding(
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
                style: const TextStyle(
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
                    final navigator = Navigator.of(
                      context,
                      rootNavigator: true,
                    );

                    final confirm = await showDialog<bool>(
                      context: navigator.context,
                      builder: (_) => AlertDialog(
                        title: Text("Delete Student"),
                        content: Text(
                          "Are you sure you want to delete this student",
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
                      await GetIt.I<StudentService>().deleteStudent(
                        id: student.id,
                      );
                      onDelete();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Delete Student completed'),
                            backgroundColor: colorScheme.tertiary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to complete Delete Student'),
                            backgroundColor: colorScheme.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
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
