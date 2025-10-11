import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_educators/firebase_options.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/app.dart';
import 'package:yaspo_educators/ui/onboarding/login/screen/login_page.dart';
import 'package:yaspo_educators/util/decoded_token.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> checkAccessToken() async {
    final tokenBox = await Hive.openBox('token');
    final accessToken = tokenBox.get('access_token');
    final tenant = await getTenantFromToken(accessToken);

    if (accessToken != null &&
        accessToken != '' &&
        tenant != null &&
        tenant.isNotEmpty) {
      return true;
    } else {
      return false;
    }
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
      home: FutureBuilder(
        future: checkAccessToken(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final hasToken = snapshot.data!;
          return hasToken ? App() : LoginPage();
        },
      ),
    );
  }
}
