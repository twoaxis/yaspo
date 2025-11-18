import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/values/spaces.dart';

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.isButtonEnabled,
    required this.isSubmitting,
    this.padding = fullscreenSpacing,
  });
  final VoidCallback? onPressed;
  final String text;
  final bool isButtonEnabled;
  final bool isSubmitting;
  final double padding;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(widget.padding),
      child: ElevatedButton(
        onPressed: widget.isButtonEnabled && !widget.isSubmitting
            ? widget.onPressed
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.isButtonEnabled
              ? colorScheme.primary
              : colorScheme.onPrimary.withValues(alpha: 0.3),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: widget.isSubmitting
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                widget.text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: colorScheme.surface,
                ),
              ),
      ),
    );
  }
}
