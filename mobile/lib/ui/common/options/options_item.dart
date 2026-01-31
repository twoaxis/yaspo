import 'package:flutter/material.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class OptionsItem extends StatelessWidget {
  const OptionsItem({super.key, required this.iconKey, required this.options});

  final Key iconKey;
  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: iconKey,
      icon: Icon(
        Icons.more_vert,
        size: 24,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (_) {
            return Padding(
              padding: const EdgeInsets.all(fullscreenSpacing),
              child: Column(mainAxisSize: MainAxisSize.min, children: options),
            );
          },
        );
      },
    );
  }
}
