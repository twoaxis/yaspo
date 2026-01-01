import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.testKey = "",
  });

  final VoidCallback? onPressed;
  final String text;
  final bool enabled;
  final String testKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        key: Key(testKey),
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? colorScheme.primary
              : colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: enabled ? onPressed : null,
        child: Text(
          text,
          style: TextStyle(
            color: enabled ? colorScheme.surface : colorScheme.surfaceContainer,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
