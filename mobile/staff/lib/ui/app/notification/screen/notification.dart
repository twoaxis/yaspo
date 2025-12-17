import 'package:flutter/material.dart';
import 'package:yaspo_staff/services/notification_service.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/app.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 27),
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back,
                  color: colorScheme.onPrimary,
                  size: 25,
                ),
              ),
            ),
            const SizedBox(height: 23),
            Text(
              "Allow notifications to stay\non track with your learning!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Get reminders, course updates, and\nimportant announcements.\nYou can change your notification settings\nanytime.",
              style: TextStyle(
                fontSize: 16,
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 72),
            Image.asset("assets/images/notification_box.png"),
            const Spacer(),
            PrimaryButton(
              text: "Turn On Notifications",
              onPressed: () async {
                // await NotificationService().requestPermissionAndInitializeLocal();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const App()),
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => App()),
                );
              },
              child: Text(
                "Maybe Later",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
