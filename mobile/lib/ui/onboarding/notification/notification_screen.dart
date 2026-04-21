import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff_organization_host.dart';
import 'package:yaspo_mobile/ui/app/organization/student/student_organization_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/student_app_host.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  void _navigateHome(BuildContext context) {
    var user = context.read<UserCubit>().state;
    if (user == null) return;

    var tenantType = user.tenant?.type ?? TenantType.ORGANIZATION;
    var userType = user.type;

    Widget target;

    if (tenantType == TenantType.ORGANIZATION) {
      target = userType == UserType.STAFF
          ? const StaffOrganizationHost()
          : const StudentOrganizationHost();
    } else {
      target = userType == UserType.STAFF
          ? const StaffAppHost()
          : const StudentAppHost();
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => target),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    var notificationService = GetIt.I<NotificationService>();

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
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Get reminders, course updates, and important announcements. You can change your notification settings anytime.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface,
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
                  if (!context.mounted) return;
                  _navigateHome(context);
                },
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _navigateHome(context),
                child: Text(
                  "Maybe Later",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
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
