import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: colorScheme.onPrimary.withValues(alpha: 0.5),
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.center,
    );
  }
}
