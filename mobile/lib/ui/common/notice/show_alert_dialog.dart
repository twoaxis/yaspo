import 'package:flutter/material.dart';

Future<(bool confirmed, bool visibility)?> showCustomDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmText,
  bool hasInput = false,
  bool hasCheckbox = false,
  bool initialCheckboxValue = false,
  TextEditingController? controller,
  String? hintText,
}) {
  bool checkboxValue = initialCheckboxValue;

  return showDialog<(bool, bool)>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.symmetric(horizontal: 40),
            contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            constraints: const BoxConstraints(
              minWidth: 400,
              maxWidth: 400,
              minHeight: 200,
            ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                hasCheckbox
                    ? SizedBox(height: 5)
                    : hasInput
                    ? SizedBox(height: 20)
                    : SizedBox(height: 40),
                if (hasInput) ...[
                  TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: hintText,
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
                if (hasCheckbox) ...[
                  Row(
                    children: [
                      Checkbox(
                        checkColor: Theme.of(context).colorScheme.surface,
                        value: checkboxValue,
                        onChanged: (value) {
                          setState(() => checkboxValue = value ?? false);
                        },
                      ),
                      SizedBox(width: 6),
                      Text(
                        "Visibility",
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 25),
                ],
              ],
            ),
            actionsPadding: EdgeInsets.fromLTRB(12, 0, 12, 12),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context, (false, checkboxValue));
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, (true, checkboxValue));
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        confirmText,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}
