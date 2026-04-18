import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/app_info_section.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/more_options_list.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/profile/profile_info_screen.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/ui/onboarding/onboarding/onboarding_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  Widget build(BuildContext context) {
    Future<void> logout() async {
      String? fcmToken = await GetIt.I<NotificationService>().getFcmToken();

      String? refreshToken = await GetIt.I<TokenStorageService>()
          .getRefreshToken();

      await GetIt.I<AuthService>().logout(refreshToken!, fcmToken!);
      await GetIt.I<TokenStorageService>().clearTokens();
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_logout',
        parameters: {'type': 'staff', 'status': 'success'},
      );
      await GetIt.I<AnalyticsService>().clearUser();

      if (context.mounted) {
        context.read<UserCubit>().setUserModel(null);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          (route) => false,
        );
      }
    }

    List<Map<String, dynamic>> optionsData = [
      {
        "icon": Icons.groups,
        "title": 'Students',
        "permission": Permission.MANAGE_STUDENTS,
        "page": StudentsScreen(classId: classId),
      },
      {
        "icon": Icons.list,
        "title": 'Quizzes',
        "permission": Permission.EDUCATOR,
        "page": QuizzesScreen(classId: classId),
      },
      {
        "icon": Icons.file_copy_outlined,
        "title": 'Grade Sheets',
        "permission": Permission.EDUCATOR,
        "page": GradeSheets(classId: classId),
      },
      {
        "icon": Icons.shield,
        "title": 'Staff',
        "permission": Permission.MANAGE_STAFF,
        "page": StaffScreen(classId: classId),
      },
      {
        "icon": Icons.settings,
        "title": "Class Settings",
        "permission": null,
        "page": ClassSettingsScreen(classId: classId),
      },
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<UserCubit, User?>(
                builder: (context, user) {
                  if (user == null || user.tenant == null) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    user.tenant!.name,
                    style: TextStyle(
                      fontSize: 24,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              SizedBox(height: 24),
              BlocBuilder<UserCubit, User?>(
                builder: (context, user) {
                  return InkWell(
                    onTap: () {
                      if (user == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileInfoScreen(
                            staff: Staff(
                              id: user.id,
                              name: user.name,
                              email: user.email,
                              permissions: user.permissions,
                              createdAt: DateTime.now().toIso8601String(),
                            ),
                            onDelete: () {},
                            onUpdate: () {},
                            isFromMore: true,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              child: Image.asset(
                                "assets/images/profile_picture.png",
                                width: 50,
                                height: 50,
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.name ?? 'You',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'Account Settings',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 12,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_outlined,
                              size: 24,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 25),
              const MoreOptionsList(),
              SizedBox(height: 15),
              InkWell(
                onTap: logout,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Sign out',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const AppInfoSection(),
            ],
          ),
        ),
      ),
    );
  }
}
