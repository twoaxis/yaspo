import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';
import 'package:yaspo_mobile/abstract/download_csv_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/firebase_options.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/services/remote_connectivity_service.dart';
import 'package:yaspo_mobile/services/hive_token_storage_service.dart';
import 'package:yaspo_mobile/services/local_cache_service.dart';
import 'package:yaspo_mobile/services/remote_analytics_service.dart';
import 'package:yaspo_mobile/services/remote_announcement_service.dart';
import 'package:yaspo_mobile/services/remote_assignment_service.dart';
import 'package:yaspo_mobile/services/remote_auth_service.dart';
import 'package:yaspo_mobile/services/remote_download_csv_service.dart';
import 'package:yaspo_mobile/services/remote_grade_sheet_service.dart';
import 'package:yaspo_mobile/services/remote_notification_service.dart';
import 'package:yaspo_mobile/services/remote_quiz_service.dart';
import 'package:yaspo_mobile/services/remote_staff_service.dart';
import 'package:yaspo_mobile/services/remote_student_service.dart';
import 'package:yaspo_mobile/services/remote_tenant_service.dart';
import 'package:yaspo_mobile/services/remote_class_service.dart';
import 'package:yaspo_mobile/services/remote_user_service.dart';
import 'package:yaspo_mobile/services/remote_offline_sync_service.dart';
import 'package:yaspo_mobile/services/local_credential_manager_service.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/organization/student/student_organization_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/student_app_host.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff_organization_host.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/ui/onboarding/onboarding/onboarding_screen.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/util/token_util.dart';

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();

  var userCubit = UserCubit();

  GetIt.I.registerSingleton<TokenStorageService>(HiveTokenStorageService());
  GetIt.I.registerSingleton<ConnectivityBaseService>(RemoteConnectivityService());
  GetIt.I.registerSingleton<LocalCacheBaseService>(LocalCacheService());
  GetIt.I.registerSingleton<StudentService>(RemoteStudentService());
  GetIt.I.registerSingleton<AuthService>(RemoteAuthService());
  GetIt.I.registerSingleton<TenantService>(RemoteTenantService());
  GetIt.I.registerSingleton<GradeSheetService>(RemoteGradeSheetService());
  GetIt.I.registerSingleton<DownloadCsvService>(RemoteCsvDownloadService());
  GetIt.I.registerSingleton<AnnouncementService>(RemoteAnnouncementService());
  GetIt.I.registerSingleton<NotificationService>(RemoteNotificationService());
  GetIt.I.registerSingleton<AssignmentService>(RemoteAssignmentService());
  GetIt.I.registerSingleton<StaffService>(RemoteStaffService());
  GetIt.I.registerSingleton<UserService>(RemoteUserService());
  GetIt.I.registerSingleton<QuizService>(RemoteQuizService());
  GetIt.I.registerSingleton<AnalyticsService>(RemoteAnalyticsService());
  GetIt.I.registerSingleton<CredentialManagerService>(LocalCredentialManagerService());
  GetIt.I.registerSingleton<ClassService>(RemoteClassService());
  GetIt.I.registerSingleton<OfflineSyncService>(RemoteOfflineSyncService());

  await GetIt.I<CredentialManagerService>().init();

  var accessToken = await GetIt.I<TokenStorageService>().getAccessToken();

  if (accessToken != null && accessToken.isNotEmpty) {
    userCubit.setUserModel(TokenUtil.decodeToken(accessToken));
  }

  setupAuthenticatedDio();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => userCubit),
        BlocProvider(create: (context) => StudentCubit()),
        BlocProvider(create: (context) => GradeSheetCubit()),
        BlocProvider(create: (context) => GradeSheetRecordCubit()),
        BlocProvider(create: (context) => AssignedClassCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshUserToken();
  }

  Future<void> refreshUserToken() async {
    var tokenStorage = GetIt.I<TokenStorageService>();
    var authService = GetIt.I<AuthService>();

    var refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    try {
      var response = await authService.refresh(refreshToken);

      if (response.accessToken.isNotEmpty) {
        String newRefreshToken = response.refreshToken.isNotEmpty ? response.refreshToken : refreshToken;

        await tokenStorage.setTokens(response.accessToken, newRefreshToken);

        var newUser = TokenUtil.decodeToken(response.accessToken);
        if (mounted) {
          context.read<UserCubit>().setUserModel(newUser);
        }
      }
    }  catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      title: 'YASPO',
      theme: ThemeData(
        colorScheme: colorScheme,
        textTheme: GoogleFonts.senTextTheme(),
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: Theme.of(context).colorScheme.primary.withAlpha(128),
          selectionHandleColor: Theme.of(context).colorScheme.primary,
        ),
      ),
      home: isLoading
          ? Scaffold(body: Center(child: CircularProgressIndicator()))
          : BlocBuilder<UserCubit, User?>(
              builder: (context, user) {
                if (user == null) return const OnboardingScreen();

                if (user.tenant?.type == TenantType.ORGANIZATION) {
                  return switch (user.type) {
                    UserType.STAFF => const StaffOrganizationHost(),
                    UserType.STUDENT => const StudentOrganizationHost(),
                  };
                }

                return switch (user.type) {
                  UserType.STAFF => const StaffAppHost(),
                  UserType.STUDENT => const StudentAppHost(),
                };
              },
            ),
    );
  }
}
