import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class TenantDetailsWidget extends StatelessWidget {
  const TenantDetailsWidget({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "•  ",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: colorScheme.onPrimary,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: colorScheme.onPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
