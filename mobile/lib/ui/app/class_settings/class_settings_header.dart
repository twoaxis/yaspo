import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class ClassSettingsHeader extends StatelessWidget {
  const ClassSettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
