import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_educators/cubit/user/user_cubit.dart';
import 'package:yaspo_educators/firebase_options.dart';
import 'package:yaspo_educators/model/user/user_model.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/ui/onboarding/login/screen/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  runApp(BlocProvider(create: (context) => UserCubit(), child: const MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();

    checkAccessToken();
  }

  Future checkAccessToken() async {
    final tokenBox = await Hive.openBox('token');
    final accessToken = tokenBox.get('access_token');

    setState(() {
      loggedIn = accessToken != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: colorScheme,
        textTheme: GoogleFonts.senTextTheme(),
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: colorScheme.primary.withAlpha(128),
          selectionHandleColor: colorScheme.primary,
        ),
      ),
      home: BlocBuilder<UserCubit, UserModel?>(
        builder: (context, state) {
          return state == null ? LoginPage() : App();
        },
      ),
    );
  }
}
