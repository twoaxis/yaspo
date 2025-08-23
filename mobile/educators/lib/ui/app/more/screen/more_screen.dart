import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/more/widget/custom_container.dart';
import 'package:yaspo_educators/ui/app/more/widget/row_item.dart';
import 'package:yaspo_educators/values/spaces.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(fullscreenSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 27),
          Text(
            "Math 2025",
            style: TextStyle(
              fontSize: 24,
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24),
          CustomContainer(
            height: 80,
            width: 358,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 14),
                  child: ClipRRect(
                    child: Image.asset(
                      "assets/images/profile_image.webp",
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mr. Mohamed Eldahtoury',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Account Settings',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.arrow_forward_ios_outlined,
                    size: 24,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          SizedBox(height: 25),
          CustomContainer(
            width: 358,
            child: Column(
              children: [
                RowItem(icon: Icons.groups, title: 'Students', onTap: () {}),
                Divider(color: colorScheme.onSecondary),
                RowItem(icon: Icons.list, title: 'Quizzes', onTap: () {}),
                Divider(color: colorScheme.onSecondary),
                RowItem(
                  icon: Icons.file_copy_outlined,
                  title: 'Grade Sheets',
                  onTap: () {},
                ),
                Divider(color: colorScheme.onSecondary),
                RowItem(
                  icon: Icons.settings,
                  title: "Class Settings",
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
