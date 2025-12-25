import 'package:flutter/material.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class CustomPadding extends StatelessWidget {
  const CustomPadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: horizontalSpacing,
        vertical: horizontalSpacing,
      ),
      child: child,
    );
  }
}
