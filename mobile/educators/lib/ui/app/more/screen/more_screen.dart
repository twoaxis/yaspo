import 'package:flutter/material.dart';
import 'package:yaspo_educators/ui/app/more/widget/custom_container.dart';
import 'package:yaspo_educators/values/spaces.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(fullscreenSpacing),
      child: Column(
        children: [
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
          CustomContainer(height: 175, width: 358, child: Row(children: [

          ])),
        ],
      ),
    );
  }
}
