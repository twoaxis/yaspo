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
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/model/auth/auth_response_model.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/onboarding/login/login_screen.dart';

import '../../../../mocks/analytics.mocks.dart';
import '../../../../mocks/auth.mocks.dart';
import '../../../../mocks/credential_manager.mocks.dart';
import '../../../../mocks/notification.mocks.dart';
import '../../../../mocks/students.mocks.dart';
import '../../../../mocks/manual_offline_sync_mock.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';

void main() {
  late MockAuthService mockAuthService;
  late MockTokenStorageService mockTokenStorageService;
  late MockNotificationService mockNotificationService;
  late MockStudentService mockStudentService;
  late MockAnalyticsService mockAnalyticsService;
  late MockCredentialManagerService mockCredentialManagerService;

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => UserCubit()),
          BlocProvider(create: (_) => StudentCubit()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
  }

  setUp(() {
    mockAuthService = MockAuthService();
    mockTokenStorageService = MockTokenStorageService();
    mockNotificationService = MockNotificationService();
    mockStudentService = MockStudentService();
    mockAnalyticsService = MockAnalyticsService();
    mockCredentialManagerService = MockCredentialManagerService();
    GetIt.I.reset();
  });

  testWidgets("Should navigate on success", (WidgetTester tester) async {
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
      name: 'test user name',
      email: fakeEmail,
      type: UserType.STAFF,
      id: '',
      permissions: [],
    );

    String fakeAccessToken = JWT(
      fakeUser.toJson(),
    ).sign(SecretKey("test-secret"));
    String fakeRefreshToken = "fake refresh token";

    when(
      mockAuthService.login(fakeEmail, fakePassword, fakeFcmToken),
    ).thenAnswer(
          (_) async => AuthResponse(
        accessToken: fakeAccessToken,
        refreshToken: fakeRefreshToken,
      ),
    );

    when(
      mockTokenStorageService.setTokens(fakeAccessToken, fakeRefreshToken),
    ).thenAnswer((_) async {});

    when(mockNotificationService.hasPermission()).thenAnswer((_) async => true);

    when(mockStudentService.getStudents()).thenAnswer((_) async => []);
    when(mockCredentialManagerService.getCredentials()).thenAnswer((_) async => null);

    GetIt.I.registerSingleton<AuthService>(mockAuthService);
    GetIt.I.registerSingleton<TokenStorageService>(mockTokenStorageService);
    GetIt.I.registerSingleton<NotificationService>(mockNotificationService);
    GetIt.I.registerSingleton<StudentService>(mockStudentService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<CredentialManagerService>(mockCredentialManagerService);
    GetIt.I.registerSingleton<OfflineSyncService>(MockOfflineSyncService());

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);
    await tester.tap(find.byKey(const Key("login_button")));
    await tester.pumpAndSettle();

    verify(
      mockAuthService.login(fakeEmail, fakePassword, fakeFcmToken),
    ).called(1);

    verify(
      mockTokenStorageService.setTokens(fakeAccessToken, fakeRefreshToken),
    ).called(1);

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(StaffAppHost), findsOneWidget);
  });

  testWidgets("Should display error if email or password is incorrect", (
      WidgetTester tester,
      ) async {
    const fakeEmail = "test@twoaxis.org";
    const fakePassword = "fakePassword";
    const fakeFcmToken = "fakeFcmToken";

    when(
      mockNotificationService.getFcmToken(),
    ).thenAnswer((_) async => fakeFcmToken);

    when(
      mockAuthService.login(fakeEmail, fakePassword, fakeFcmToken),
    ).thenThrow(InvalidCredentialException());

    when(mockCredentialManagerService.getCredentials()).thenAnswer((_) async => null);

    GetIt.I.registerSingleton<AuthService>(mockAuthService);
    GetIt.I.registerSingleton<NotificationService>(mockNotificationService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<CredentialManagerService>(mockCredentialManagerService);
    GetIt.I.registerSingleton<OfflineSyncService>(MockOfflineSyncService());

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);
    await tester.tap(find.byKey(const Key("login_button")));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(
      mockAuthService.login(fakeEmail, fakePassword, fakeFcmToken),
    ).called(1);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text("Invalid E-mail or Password"), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text("Invalid E-mail or Password"), findsNothing);
  });
}