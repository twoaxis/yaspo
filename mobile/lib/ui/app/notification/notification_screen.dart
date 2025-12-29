import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/app.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var notificationService = GetIt.I<NotificationService>();
    var height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "Allow notifications to stay on track with your learning!",
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Get reminders, course updates, and important announcements. You can change your notification settings anytime.",
                      style: TextStyle(
                        fontSize: 16,
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Expanded(
                      child: Image.asset("assets/images/notification_box.png"),
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                text: "Turn On Notifications",
                onPressed: () async {
                  await notificationService.requestPermission();
        
                  var granted = await notificationService.hasPermission();
        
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
      ),
    );
  }
}
