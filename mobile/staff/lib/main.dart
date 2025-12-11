import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/abstract/auth_service.dart';
import 'package:yaspo_staff/abstract/download_csv_service.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/abstract/notification_service.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/abstract/tenant_service.dart';
import 'package:yaspo_staff/abstract/token_storage_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_staff/cubit/grade_sheet/grade_sheet_record_cubit.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/user_type.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/firebase_options.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/services/hive_token_storage_service.dart';
import 'package:yaspo_staff/services/remote_announcement_service.dart';
import 'package:yaspo_staff/services/remote_auth_service.dart';
import 'package:yaspo_staff/services/remote_download_csv_service.dart';
import 'package:yaspo_staff/services/remote_grade_sheet.dart';
import 'package:yaspo_staff/services/remote_notification_service.dart';
import 'package:yaspo_staff/services/remote_student_service.dart';
import 'package:yaspo_staff/services/remote_tenant_service.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/app.dart';
import 'package:yaspo_staff/ui/onboarding/login/screen/login_page.dart';
import 'package:yaspo_staff/util/token_util.dart';
import 'package:get_it/get_it.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();

  final userCubit = UserCubit();

  final students = GetIt.I.registerSingleton<StudentService>(RemoteStudentService());
  GetIt.I.registerSingleton<AuthService>(RemoteAuthService());
  GetIt.I.registerSingleton<AnnouncementService>(RemoteAnnouncementService(userCubit: userCubit));
  GetIt.I.registerSingleton<TenantService>(RemoteTenantService());
  GetIt.I.registerSingleton<GradeSheetService>(RemoteGradeSheet());
  GetIt.I.registerSingleton<TokenStorageService>(HiveTokenStorageService());
  GetIt.I.registerSingleton<DownloadCsvService>(RemoteCsvDownloadService());


  GetIt.I.registerSingleton<NotificationService>(RemoteNotificationService());
  final accessToken = await GetIt.I<TokenStorageService>().getAccessToken();

  if (accessToken != null && accessToken.isNotEmpty) {
    userCubit.setUserModel(TokenUtil.decodeToken(accessToken));
  }

  setupAuthenticatedDio();
  final studentsCubit = await students.getStudents();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => userCubit),
        BlocProvider(create: (context) => StudentCubit()..setStudents(studentsCubit)),
        BlocProvider(create: (context) => GradeSheetCubit()),
        BlocProvider(create: (context) => GradeSheetRecordCubit()),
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
  @override
  void initState() {
    super.initState();
    refreshUserToken();
  }

  Future<void> refreshUserToken() async {
    final refreshToken = await GetIt.I<TokenStorageService>().getRefreshToken();
    if (refreshToken == null) return;

    try {
      var response = await GetIt.I<AuthService>().refresh(
        refreshToken: refreshToken,
      );

      await GetIt.I<TokenStorageService>().setTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      if (mounted) {
        context.read<UserCubit>().setUserModel(
          TokenUtil.decodeToken(response.accessToken),
        );
      }
    } on InvalidCredentialException {
      await GetIt.I<TokenStorageService>().clearTokens();

      if (mounted) context.read<UserCubit>().setUserModel(null);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YASPO',
      theme: ThemeData(
        colorScheme: colorScheme,
        textTheme: GoogleFonts.senTextTheme(),
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: colorScheme.primary.withAlpha(128),
          selectionHandleColor: colorScheme.primary,
        ),
      ),
      home: BlocBuilder<UserCubit, User?>(
        builder: (context, user) => switch (user?.type) {
          null => const LoginPage(),
          UserType.STAFF => const App(),
          UserType.STUDENT => const Scaffold(
            body: Center(child: Text('Students Home Page')),
          ),
        },
      ),
    );
  }
}
