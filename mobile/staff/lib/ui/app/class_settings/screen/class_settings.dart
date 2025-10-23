import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/class_settings/screen/class_info.dart';
import 'package:yaspo_educators/ui/app/class_settings/widget/text_data.dart';
import 'package:yaspo_educators/ui/app/staff/screens/staff_screen.dart';
import 'package:yaspo_educators/ui/common/border_container.dart';
import 'package:yaspo_educators/values/spaces.dart';

class ClassSettingsScreen extends StatelessWidget {
  const ClassSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 27),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onPrimary,
                    size: 25,
                  ),
                ),
                Text(
                  'Class Settings',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 27),
            BorderedContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextData(
                    title: "Info",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return ClassInfo();
                          },
                        ),
                      );
                    },
                  ),
                  Divider(
                    color: Theme.of(context).colorScheme.onSecondary,
                    height: 2,
                  ),
                  TextData(
                    title: "Staff",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => StaffScreen()),
                      );
                    },
                  ),
                  Divider(
                    color: Theme.of(context).colorScheme.onSecondary,
                    height: 2,
                  ),
                  TextData(title: "Billing", onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
