import 'package:flutter/material.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';

class EducatorClassSection extends StatelessWidget {
  final bool loadingClasses;
  final List<ClassModel> availableClasses;
  final Set<String> selectedClassIds;
  final Function(String, bool) onClassChanged;

  const EducatorClassSection({
    super.key,
    required this.loadingClasses,
    required this.availableClasses,
    required this.selectedClassIds,
    required this.onClassChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Divider(
          color: Theme.of(context).colorScheme.outline,
          height: 3,
          thickness: 2.5,
        ),
        const SizedBox(height: 10),
        Text(
          'Assign Classes',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        if (loadingClasses)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (availableClasses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              "No classes available to assign.",
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          )
        else
          Column(
            children: availableClasses.map((cls) {
              return CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                checkColor: Theme.of(context).colorScheme.surface,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  cls.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                value: selectedClassIds.contains(cls.id),
                onChanged: (v) => onClassChanged(cls.id, v ?? false),
              );
            }).toList(),
          ),
      ],
    );
  }
}
