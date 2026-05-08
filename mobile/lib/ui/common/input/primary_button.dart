import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.testKey = "",
    this.backgroundColor,
    this.textColor,
    this.danger = false,
  });

  final VoidCallback? onPressed;
  final String text;
  final bool enabled;
  final bool danger;
  final String testKey;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: 385,
      child: ElevatedButton(
        key: Key(testKey),
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? (danger ? Colors.red : (backgroundColor ?? Theme.of(context).colorScheme.primary))
              : Theme.of(context).colorScheme.onSurfaceVariant,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: enabled ? onPressed : null,
        child: Text(
          text,
          style: TextStyle(
            color: enabled
                ? (textColor ?? Theme.of(context).colorScheme.surface)
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
