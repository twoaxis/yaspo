import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_staff/abstract/auth_service.dart';
import 'package:yaspo_staff/abstract/token_storage_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/tenant_type.dart';
import 'package:yaspo_staff/enums/user_type.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/model/auth/auth_response_model.dart';
import 'package:yaspo_staff/model/tenant/tenant.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/ui/app/app.dart';
import 'package:yaspo_staff/ui/onboarding/login/screen/login_page.dart';
import '../../../../mocks/auth.mocks.dart';
import 'package:flutter_test/flutter_test.dart';

@GenerateMocks([AuthService, TokenStorageService])
void main() {
  late MockAuthService mockAuthService;
  late MockTokenStorageService mockTokenStorageService;

  setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (BuildContext context) => UserCubit(),
        child: MaterialApp(home: LoginPage()),
      ),
    );
  }

  setUp(() {
    mockAuthService = MockAuthService();
    mockTokenStorageService = MockTokenStorageService();

    GetIt.I.reset();
  });

  testWidgets("Should navigate on success", (WidgetTester tester) async {
    String fakeEmail = "test@twoaxis.org";
    String fakePassword = "fakePassword";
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
    String fakeRefreshToken = "fake refresh (token";

    when(
      mockAuthService.login(
        email: anyNamed("email"),
        password: anyNamed("password"),
      ),
    ).thenAnswer(
      (_) async => AuthResponse(
        accessToken: fakeAccessToken,
        refreshToken: fakeRefreshToken,
      ),
    );
    when(
      mockTokenStorageService.setTokens(
        accessToken: anyNamed("accessToken"),
        refreshToken: anyNamed("refreshToken"),
      ),
    ).thenAnswer((_) async => Future.value());

    GetIt.I.registerSingleton<AuthService>(mockAuthService);
    GetIt.I.registerSingleton<TokenStorageService>(mockTokenStorageService);

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);

    await tester.tap(find.byKey(const Key("login_button")));
    await tester.pumpAndSettle();

    verify(
      mockAuthService.login(email: fakeEmail, password: fakePassword),
    ).called(1);
    verify(
      mockTokenStorageService.setTokens(
        accessToken: fakeAccessToken,
        refreshToken: fakeRefreshToken,
      ),
    ).called(1);

    expect(find.byType(LoginPage), findsNothing);
    expect(find.byType(App), findsOne);
  });

  testWidgets("Should display error if user type is not STAFF", (
    WidgetTester tester,
  ) async {
    String fakeEmail = "test@twoaxis.org";
    String fakePassword = "fakePassword";
    Tenant fakeTenant = Tenant(
      id: "test tenant Id",
      name: "test tenant name",
      type: TenantType.SINGLE_CLASS,
    );
    User fakeUser = User(
      tenant: fakeTenant,
      name: 'test user name',
      email: fakeEmail,
      type: UserType.STUDENT,
      id: '',
      permissions: [],
    );
    String fakeAccessToken = JWT(
      fakeUser.toJson(),
    ).sign(SecretKey("test-secret"));
    String fakeRefreshToken = "fake refresh (token";

    when(
      mockAuthService.login(
        email: anyNamed("email"),
        password: anyNamed("password"),
      ),
    ).thenAnswer(
      (_) async => AuthResponse(
        accessToken: fakeAccessToken,
        refreshToken: fakeRefreshToken,
      ),
    );

    GetIt.I.registerSingleton<AuthService>(mockAuthService);

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);

    await tester.tap(find.byKey(const Key("login_button")));
    await tester.pumpAndSettle();

    verify(
      mockAuthService.login(email: fakeEmail, password: fakePassword),
    ).called(1);

    expect(find.byType(LoginPage), findsOne);
    expect(find.text("This app is for staff only."), findsOne);
  });

  testWidgets("Should display error if email or password is incorrect", (
    WidgetTester tester,
  ) async {
    String fakeEmail = "test@twoaxis.org";
    String fakePassword = "fakePassword";

    when(
      mockAuthService.login(
        email: anyNamed("email"),
        password: anyNamed("password"),
      ),
    ).thenThrow(InvalidCredentialException());

    GetIt.I.registerSingleton<AuthService>(mockAuthService);

    await setupWidget(tester);

    await tester.enterText(find.byKey(const Key("email")), fakeEmail);
    await tester.enterText(find.byKey(const Key("password")), fakePassword);

    await tester.tap(find.byKey(const Key("login_button")));
    await tester.pumpAndSettle();

    verify(
      mockAuthService.login(email: fakeEmail, password: fakePassword),
    ).called(1);

    expect(find.byType(LoginPage), findsOne);
    expect(find.text("Invalid email or password."), findsOne);
  });
}
