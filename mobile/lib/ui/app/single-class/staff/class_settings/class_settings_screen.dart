import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_info_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_settings_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/settings_tile.dart';
import 'package:yaspo_mobile/ui/common/billing/billing_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ClassSettingsScreen extends StatelessWidget {
  const ClassSettingsScreen({super.key, this.classId = 'single'});
  final String classId;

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
              const SizedBox(height: 15),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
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
                              return ClassInfoScreen(classId: classId);
                            },
                          ),
                        );
                      },
                    ),
                    Divider(
                      color: Theme.of(context).colorScheme.outline,
                      height: 2,
                    ),
                    SettingsTile(
                      title: 'Billing', 
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BillingScreen(isOrganization: false),
                          ),
                        );
                      }
                    ),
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
