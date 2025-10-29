import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_staff/abstract/auth_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/firebase_options.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/services/remote_auth_service.dart';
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

  final tokenBox = await Hive.openBox('token');
  final accessToken = tokenBox.get('access_token');

  if (accessToken != null && accessToken.isNotEmpty) {
    userCubit.setUserModel(TokenUtil.decodeToken(accessToken));
  }

  GetIt.I.registerSingleton<AuthService>(RemoteAuthService());

  runApp(BlocProvider(create: (context) => userCubit, child: const MyApp()));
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
    final tokenBox = await Hive.openBox('token');
    final refreshToken = tokenBox.get('refresh_token');

    try {
      var response = await GetIt.I<AuthService>().refresh(refreshToken: refreshToken);

      await tokenBox.putAll({
        "access_token": response.accessToken,
        "refresh_token": response.refreshToken,
      });

      if (mounted) {
        context.read<UserCubit>().setUserModel(
          TokenUtil.decodeToken(response.accessToken),
        );
      }
    } on InvalidCredentialException {
      await tokenBox.delete('access_token');
      await tokenBox.delete('refresh_token');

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
        builder: (context, user) {
          return user == null ? const LoginPage() : const App();
        },
      ),
    );
  }
}
