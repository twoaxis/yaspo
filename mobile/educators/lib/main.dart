import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yaspo_educators/firebase_options.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
//import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/ui/onboarding/login/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      home: const LoginPage(),
    );
  }
}
