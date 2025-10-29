import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_educators/cubit/user/user_cubit.dart';
import 'package:yaspo_educators/exceptions/auth_exceptions.dart';
import 'package:yaspo_educators/firebase_options.dart';
import 'package:yaspo_educators/model/user/user.dart';
import 'package:yaspo_educators/services/auth/auth_service.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/announcements/screen/add_announcements.dart';
import 'package:yaspo_educators/ui/app/announcements/screen/announcements.dart';
import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/ui/app/class_settings/screen/class_info.dart';
import 'package:yaspo_educators/ui/app/class_settings/screen/class_settings.dart';
import 'package:yaspo_educators/ui/onboarding/login/screen/login_page.dart';
import 'package:yaspo_educators/util/token_util.dart';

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
      var response = await AuthService().refresh(refreshToken: refreshToken);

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
      title: 'YASPO Educators',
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
          // return user == null ? const LoginPage() : const App();
          return ClassSettingsScreen();
        },
      ),
    );
  }
}
