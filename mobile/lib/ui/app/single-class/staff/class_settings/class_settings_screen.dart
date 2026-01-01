import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_info_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_settings_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/settings_tile.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/screens/staff_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ClassSettingsScreen extends StatelessWidget {
  const ClassSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClassSettingsHeader(),
              SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSecondary,
                    width: 1,
                  ),
                ),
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
                              return ClassInfoScreen();
                            },
                          ),
                        );
                      },
                    ),

                    Divider(
                      color: Theme.of(context).colorScheme.onSecondary,
                      height: 2,
                    ),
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
                    SettingsTile(title: 'Billing', onTap: () {}),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
