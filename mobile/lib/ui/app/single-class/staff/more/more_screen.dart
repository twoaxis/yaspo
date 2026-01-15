import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_settings_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/grade_sheets_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/row_item.dart';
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

      if (context.mounted) {
        context.read<UserCubit>().setUserModel(null);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }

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
                      color: colorScheme.primary,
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
                    color: Theme.of(context).colorScheme.onSecondary,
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
                                      ).colorScheme.onPrimary,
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
                                    ).colorScheme.onPrimary,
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
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),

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
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSecondary,
                    width: 1,
                  ),
                ),
                child: BlocBuilder<UserCubit, User?>(
                  builder: (context, user) {
                    if (user == null) return const SizedBox.shrink();

                    List<Widget> items = [];

                    if (user.permissions.contains(Permission.MANAGE_STUDENTS)) {
                      items.add(
                        RowItem(
                          icon: Icons.groups,
                          title: 'Students',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StudentsScreen(),
                              ),
                            );
                          },
                        ),
                      );
                      items.add(
                        Divider(
                          color: Theme.of(context).colorScheme.onSecondary,
                          height: 2,
                        ),
                      );
                    }

                    items.add(
                      RowItem(icon: Icons.list, title: 'Quizzes', onTap: () {}),
                    );
                    items.add(
                      Divider(
                        color: Theme.of(context).colorScheme.onSecondary,
                        height: 2,
                      ),
                    );

                    if (user.permissions.contains(Permission.EDUCATOR)) {
                      items.add(
                        RowItem(
                          icon: Icons.file_copy_outlined,
                          title: 'Grade Sheets',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => GradeSheets()),
                            );
                          },
                        ),
                      );
                      items.add(
                        Divider(
                          color: Theme.of(context).colorScheme.onSecondary,
                          height: 2,
                        ),
                      );
                    }

                    items.add(
                      RowItem(
                        icon: Icons.settings,
                        title: "Class Settings",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ClassSettingsScreen(),
                            ),
                          );
                        },
                      ),
                    );

                    return Column(children: items);
                  },
                ),
              ),
              SizedBox(height: 15),
              InkWell(
                onTap: () async {
                  await GetIt.I<TokenStorageService>().clearTokens();
                  if (context.mounted) {
                    context.read<UserCubit>().setUserModel(null);
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingScreen(),
                      ),
                      (route) => false,
                    );
                  }
                  await logout();
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSecondary,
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
                    color: Theme.of(context).colorScheme.onSecondary,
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
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'App Version',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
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
                              ).colorScheme.onPrimary.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Theme.of(context).colorScheme.onSecondary,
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
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Build Number',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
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
                              ).colorScheme.onPrimary.withValues(alpha: 0.6),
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
