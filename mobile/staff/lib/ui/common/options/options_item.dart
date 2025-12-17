import 'package:flutter/material.dart';
import 'package:yaspo_staff/model/option/option_data.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/options/option_tile.dart';
import 'package:yaspo_staff/values/spaces.dart';

class OptionsItem extends StatelessWidget {
  const OptionsItem({
    super.key,
    required this.iconKey,
    required this.options,
  });

  final Key iconKey;
  final List<OptionData> options;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: iconKey,
      icon: Icon(Icons.more_vert, size: 24, color: colorScheme.onPrimary),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: colorScheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (_) {
            return Padding(
              padding: const EdgeInsets.all(fullscreenSpacing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: options
                    .map((option) => OptionTile(option: option))
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }
}
