import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/class_settings/screen/class_info.dart';
import 'package:yaspo_staff/ui/app/class_settings/widget/settings_tile.dart';
import 'package:yaspo_staff/ui/app/staff/screens/staff_screen.dart';
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/values/spaces.dart';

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
                  SettingsTile(
                    title: 'Info',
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
                  BlocBuilder<UserCubit, User?>(
                    builder: (BuildContext context, User? user) {
                      if (user?.permissions.contains(Permission.MANAGE_STAFF) ??
                          false) {
                        return Column(
                          children: [
                            SettingsTile(
                              title: 'Staff',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StaffScreen(),
                                  ),
                                );
                              },
                            ),
                            Divider(
                              color: Theme.of(context).colorScheme.onSecondary,
                              height: 2,
                            ),
                          ],
                        );
                      }
                      return SizedBox();
                    },
                  ),
                  SettingsTile(title: 'Billing', onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
