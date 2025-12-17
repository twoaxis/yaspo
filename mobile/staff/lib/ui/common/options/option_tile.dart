import 'package:flutter/material.dart';
import 'package:yaspo_staff/model/option/option_data.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/values/spaces.dart';

class OptionTile extends StatelessWidget {
  const OptionTile({super.key, required this.option});

  final OptionData option;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: option.key,
      onTap: () async {
        final navigator = Navigator.of(context, rootNavigator: true);

        if (option.confirmTitle != null) {
          final confirm = await showDialog<bool>(
            context: navigator.context,
            builder: (_) => AlertDialog(
              title: Text(option.confirmTitle!),
              content: Text(option.confirmMessage!),
              actions: [
                TextButton(
                  onPressed: () {
                    navigator.pop(false);
                    navigator.pop();
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    navigator.pop(true);
                    navigator.pop();
                  },
                  child: Text(option.confirmActionText!),
                ),
              ],
            ),
          );
          if (confirm != true) return;
        } else {
          navigator.pop();
        }

        try {
          await option.onTap();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${option.label} completed'),
                backgroundColor: colorScheme.tertiary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to complete ${option.label}'),
                backgroundColor: colorScheme.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: BorderedContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: horizontalSpacing,
              vertical: verticalSpacing,
            ),
            child: Row(
              children: [
                Icon(option.icon, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      color: colorScheme.onPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
