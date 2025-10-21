import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:yaspo_educators/cubit/user/user_cubit.dart';
import 'package:yaspo_educators/firebase_options.dart';
import 'package:yaspo_educators/model/user/user_model.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/ui/onboarding/login/screen/login_page.dart';
import 'package:yaspo_educators/util/decoded_token.dart';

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
  bool pending = true;

  @override
  void initState() {
    super.initState();
    checkUserLoggedInState();
  }

  Future<void> checkUserLoggedInState() async {
    final tokenBox = await Hive.openBox('token');
    final accessToken = tokenBox.get('access_token');

    if (accessToken != null && accessToken.isNotEmpty) {
      final isExpired = JwtDecoder.isExpired(accessToken);
      if (!isExpired) {
        final user = TokenUtil.decodeToken(accessToken);
        if (mounted) {
          context.read<UserCubit>().setUserModel(user);
        }
      } else {
        await tokenBox.delete('access_token');
      }
    }

    if (mounted) {
      setState(() => pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yaspo Educators',
      theme: ThemeData(
        colorScheme: colorScheme,
        textTheme: GoogleFonts.senTextTheme(),
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: colorScheme.primary.withAlpha(128),
          selectionHandleColor: colorScheme.primary,
        ),
      ),
      home: pending
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : BlocBuilder<UserCubit, UserModel?>(
              builder: (context, user) {
                return user == null ? const LoginPage() : const App();
              },
            ),
    );
  }
}
