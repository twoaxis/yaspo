import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/class_settings/widget/text_data.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: TextData(title: title),
      ),
    );
  }
}
