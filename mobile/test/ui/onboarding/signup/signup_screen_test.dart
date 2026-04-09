import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/model/auth/auth_response_model.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/onboarding/signup/signup_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_screen.dart';

import '../../../mocks/analytics.mocks.dart';
import '../../../mocks/auth.mocks.dart';
import '../../../mocks/credential_manager.mocks.dart';
import '../../../mocks/notification.mocks.dart';

void main() {
  late MockAuthService mockAuthService;
  late MockTokenStorageService mockTokenStorageService;
  late MockNotificationService mockNotificationService;
  late MockAnalyticsService mockAnalyticsService;
  late MockCredentialManagerService mockCredentialManagerService;

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => UserCubit(),
        child: const MaterialApp(home: SignupScreen()),
      ),
    );
  }

  setUp(() {
    mockAuthService = MockAuthService();
    mockTokenStorageService = MockTokenStorageService();
    mockNotificationService = MockNotificationService();
    mockAnalyticsService = MockAnalyticsService();
    mockCredentialManagerService = MockCredentialManagerService();
    GetIt.I.reset();
  });

  testWidgets("Should navigate to TenantScreen on success", (
      WidgetTester tester,
      ) async {
    const fakeName = "John Doe";
    const fakeEmail = "test@twoaxis.org";
    const fakePassword = "fakePassword";
    const fakeFcmToken = "fakeFcmToken";

    when(
      mockNotificationService.getFcmToken(),
    ).thenAnswer((_) async => fakeFcmToken);

    Tenant fakeTenant = Tenant(
      id: "test tenant Id",
      name: "test tenant name",
      type: TenantType.SINGLE_CLASS,
    );

    User fakeUser = User(
      tenant: fakeTenant,
      name: fakeName,
      email: fakeEmail,
      type: UserType.STAFF,
      id: 'userId',
      permissions: [],
    );

    String fakeAccessToken = JWT(
      fakeUser.toJson(),
    ).sign(SecretKey("test-secret"));
    String fakeRefreshToken = "fake refresh token";

    when(
      mockAuthService.signup(fakeName, fakeEmail, fakePassword, fakeFcmToken),
    ).thenAnswer(
          (_) async => AuthResponse(
        accessToken: fakeAccessToken,
        refreshToken: fakeRefreshToken,
      ),
    );

    when(
      mockTokenStorageService.setTokens(fakeAccessToken, fakeRefreshToken),
    ).thenAnswer((_) async {});
    when(mockCredentialManagerService.getCredentials()).thenAnswer((_) async => null);
    when(mockCredentialManagerService.saveCredentials(any, any)).thenAnswer((_) async {});

    GetIt.I.registerSingleton<AuthService>(mockAuthService);
    GetIt.I.registerSingleton<TokenStorageService>(mockTokenStorageService);
    GetIt.I.registerSingleton<NotificationService>(mockNotificationService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<CredentialManagerService>(mockCredentialManagerService);

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("name")), fakeName);
    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);
    await tester.enterText(
      find.byKey(const Key("confirm_password")),
      fakePassword,
    );

    await tester.ensureVisible(find.byKey(const Key("signup_button")));
    await tester.tap(find.byKey(const Key("signup_button")));
    await tester.pumpAndSettle();

    verify(
      mockAuthService.signup(fakeName, fakeEmail, fakePassword, fakeFcmToken),
    ).called(1);
    verify(
      mockTokenStorageService.setTokens(fakeAccessToken, fakeRefreshToken),
    ).called(1);

    expect(find.byType(SignupScreen), findsNothing);
    expect(find.byType(TenantScreen), findsOneWidget);
  });

  testWidgets("Should show error if user already exists", (
      WidgetTester tester,
      ) async {
    const fakeName = "John Doe";
    const fakeEmail = "test@twoaxis.org";
    const fakePassword = "fakePassword";
    const fakeFcmToken = "fakeFcmToken";

    when(
      mockNotificationService.getFcmToken(),
    ).thenAnswer((_) async => fakeFcmToken);

    when(
      mockAuthService.signup(fakeName, fakeEmail, fakePassword, fakeFcmToken),
    ).thenThrow(UserExistException());

    GetIt.I.registerSingleton<AuthService>(mockAuthService);
    GetIt.I.registerSingleton<TokenStorageService>(mockTokenStorageService);
    GetIt.I.registerSingleton<NotificationService>(mockNotificationService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<CredentialManagerService>(mockCredentialManagerService);

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("name")), fakeName);
    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);
    await tester.enterText(
      find.byKey(const Key("confirm_password")),
      fakePassword,
    );

    await tester.ensureVisible(find.byKey(const Key("signup_button")));
    await tester.tap(find.byKey(const Key("signup_button")));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 3000));

    verify(
      mockAuthService.signup(fakeName, fakeEmail, fakePassword, fakeFcmToken),
    ).called(1);

    expect(find.text("User already exist"), findsOneWidget);
  });
}