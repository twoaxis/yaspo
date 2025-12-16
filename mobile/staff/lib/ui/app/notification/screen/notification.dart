import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/notification_service.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/app.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/values/spaces.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationService = GetIt.I<NotificationService>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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

            const SizedBox(height: 72),
            Image.asset("assets/images/notification_box.png"),

            const SizedBox(height: 180),
            PrimaryButton(
              text: "Turn On Notifications",
              onPressed: () async {
                await notificationService.requestPermission();

                final granted = await notificationService.hasPermission();

                if (!context.mounted) return;

                if (granted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const App()),
                    (_) => false,
                  );
                }
              },
            ),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const App()),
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
          ],
        ),
      ),
    );
  }
}
