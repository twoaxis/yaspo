import 'package:flutter/material.dart';
import 'package:yaspo_educators/ui/common/custom_padding.dart';

class TextData extends StatelessWidget {
  const TextData({super.key, required this.title, required this.onTap});

  final String title;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPadding(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
