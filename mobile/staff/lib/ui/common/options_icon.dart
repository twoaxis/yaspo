import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/values/spaces.dart';

class OptionsIcon extends StatelessWidget {
  const OptionsIcon({
    super.key,
    required this.titleText,
    required this.contentText,
    required this.optionKey,
    required this.deleteKey,
    required this.onDelete,
    required this.deleteRequest,
  });

  final String titleText;
  final String contentText;
  final Key optionKey;
  final Key deleteKey;
  final VoidCallback onDelete;
  final VoidCallback deleteRequest;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: optionKey,
      icon: Icon(Icons.more_vert, size: 24, color: colorScheme.onPrimary),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: colorScheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (context) {
            return GestureDetector(
              key: deleteKey,
              onTap: () async {
                Navigator.pop(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Delete $titleText'),
                    content: Text(
                      'Are you sure you want to delete this $contentText?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  try {
                    deleteRequest();
                    onDelete();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$titleText deleted successfully'),
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Sorry: Failed to delete $contentText'),
                          backgroundColor: colorScheme.primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(fullscreenSpacing),
                child: BorderedContainer(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: horizontalSpacing,
                      vertical: verticalSpacing,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.delete, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Delete $titleText",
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
          },
        );
      },
    );
  }
}
