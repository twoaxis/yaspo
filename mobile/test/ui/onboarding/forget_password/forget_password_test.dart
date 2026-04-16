import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/forget_password_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/verify_otp_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/reset_password_screen.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';

import '../../../../test/mocks/analytics.mocks.dart';
import '../../../../test/mocks/auth.mocks.dart';

void main() {
  late MockAuthService mockAuthService;
  late MockAnalyticsService mockAnalyticsService;

  Future<void> setupWidget(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1500, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider(create: (_) => UserCubit())],
        child: MaterialApp(home: screen),
      ),
    );
  }

  setUpAll(() {
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exceptionAsString().contains('A RenderFlex overflowed') ||
          details.exceptionAsString().contains('Looking up a deactivated widget\'s ancestor')) {
        return;
      }
      FlutterError.dumpErrorToConsole(details);
    };
  });

  setUp(() {
    mockAuthService = MockAuthService();
    mockAnalyticsService = MockAnalyticsService();

    GetIt.I.reset();
  });

  group('ForgetPasswordScreen Tests', () {
    testWidgets('Should display error if email is invalid', (WidgetTester tester) async {
      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

      await setupWidget(tester, const ForgetPasswordScreen());

      await tester.enterText(find.byType(ThemedInputField), "invalid-email");
      await tester.tap(find.byType(PrimaryButton));
      await tester.pump();

      expect(find.text("Please enter a valid email address."), findsOneWidget);
    });

    testWidgets('Should navigate to VerifyOtpScreen on success', (WidgetTester tester) async {
      var email = "test@example.com";
      
      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
      
      when(mockAuthService.resetPassword(email)).thenAnswer((_) async => {});

      await setupWidget(tester, ForgetPasswordScreen());

      await tester.enterText(find.byType(ThemedInputField), email);
      await tester.tap(find.byType(PrimaryButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      verify(mockAuthService.resetPassword(email)).called(1);
      expect(find.byType(VerifyOtpScreen), findsOneWidget);
    });
  });

  group('VerifyOtpScreen Tests', () {
    testWidgets('Should navigate to ResetPasswordScreen on success', (WidgetTester tester) async {
      var email = "test@example.com";
      var otp = "123456";

      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

      when(mockAuthService.resetPasswordVerify(email, otp)).thenAnswer((_) async => {});

      await setupWidget(tester, VerifyOtpScreen(email: email));

      await tester.enterText(find.byType(ThemedInputField), otp);
      await tester.tap(find.byType(PrimaryButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      verify(mockAuthService.resetPasswordVerify(email, otp)).called(1);
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });

    testWidgets('Should clear input and show "Enter new code" on failure', (WidgetTester tester) async {
      var email = "test@example.com";
      var otp = "wrong";

      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

      when(mockAuthService.resetPasswordVerify(email, otp)).thenThrow(Exception());
      when(mockAuthService.resetPassword(email)).thenAnswer((_) async => {});

      await setupWidget(tester, VerifyOtpScreen(email: email));

      await tester.enterText(find.byType(ThemedInputField), otp);
      await tester.tap(find.byType(PrimaryButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text("Enter new code"), findsOneWidget);
      verify(mockAuthService.resetPassword(email)).called(1);
    });
  });

  group('ResetPasswordScreen Tests', () {
    testWidgets('Should submit reset request on success', (WidgetTester tester) async {
      var email = "test@example.com";
      var otp = "123456";
      var password = "newPassword123";

      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

      when(mockAuthService.resetPasswordSubmit(email, otp, password)).thenAnswer((_) async => {});

      await setupWidget(tester, ResetPasswordScreen(email: email, otp: otp));

      await tester.enterText(find.byType(ThemedInputField).first, password);
      await tester.enterText(find.byType(ThemedInputField).last, password);
      await tester.tap(find.byType(PrimaryButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      verify(mockAuthService.resetPasswordSubmit(email, otp, password)).called(1);
    });

    testWidgets('Should show error if passwords do not match', (WidgetTester tester) async {
      GetIt.I.allowReassignment = true;
      GetIt.I.registerSingleton<AuthService>(mockAuthService);
      GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

      await setupWidget(tester, ResetPasswordScreen(email: "e", otp: "o"));

      await tester.enterText(find.byType(ThemedInputField).first, "p123456");
      await tester.enterText(find.byType(ThemedInputField).last, "p2123456");
      await tester.tap(find.byType(PrimaryButton));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.textContaining("Passwords do not match"), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
