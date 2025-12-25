import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/common/custom_padding.dart';

class TextData extends StatelessWidget {
  const TextData({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return CustomPadding(
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
    );
  }
}
