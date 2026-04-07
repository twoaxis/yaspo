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
import 'package:yaspo_mobile/ui/app/profile/profile_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_settings_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/grade_sheets_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/row_item.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/quizzes_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/staff_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/students_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/onboarding/onboarding_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:yaspo_mobile/values/version.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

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
        "page": StudentsScreen(),
      },
      {
        "icon": Icons.list,
        "title": 'Quizzes',
        "permission": Permission.EDUCATOR,
        "page": const QuizzesScreen(),
      },
      {
        "icon": Icons.file_copy_outlined,
        "title": 'Grade Sheets',
        "permission": Permission.EDUCATOR,
        "page": GradeSheets(),
      },
      {
        "icon": Icons.shield,
        "title": 'Staff',
        "permission": Permission.MANAGE_STAFF,
        "page": StaffScreen(),
      },
      {
        "icon": Icons.settings,
        "title": "Class Settings",
        "permission": null,
        "page": ClassSettingsScreen(),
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
              Container(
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
                            BlocBuilder<UserCubit, User?>(
                              builder: (context, user) {
                                if (user == null) {
                                  return Text(
                                    'You',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  );
                                }
                                return Text(
                                  user.name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 1),
                            Text(
                              'Account Settings',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        icon: Icon(
                          Icons.arrow_forward_ios_outlined,
                          size: 24,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1,
                  ),
                ),
                child: BlocBuilder<UserCubit, User?>(
                  builder: (context, user) {
                    if (user == null) return const SizedBox.shrink();

                    var filteredOptions = optionsData.where((option) {
                      Permission? permission = option['permission'];
                      if (permission == null) return true;
                      return user.permissions.contains(permission);
                    }).toList();

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredOptions.length,
                      separatorBuilder: (context, index) => Divider(
                        color: Theme.of(context).colorScheme.outline,
                        height: 2,
                      ),
                      itemBuilder: (context, index) {
                        var option = filteredOptions[index];

                        return RowItem(
                          icon: option['icon'],
                          title: option['title'],
                          onTap: () {
                            var page = option['page'];
                            if (page == null) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => page),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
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
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.build,
                                size: 20,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'App Version',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            VERSION,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Theme.of(context).colorScheme.outline,
                      height: 2,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.build,
                                size: 20,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Build Number',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            BUILD_NUMBER.toString(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
