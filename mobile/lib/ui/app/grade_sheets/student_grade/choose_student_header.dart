import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class ChooseStudentHeader extends StatelessWidget {
  const ChooseStudentHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: colorScheme.onPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Choose a student',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}
