import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/enums/tenant_type.dart';
import 'package:yaspo_staff/enums/user_type.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';
import 'package:yaspo_staff/model/tenant/tenant.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/ui/app/announcements/screen/add_announcement.dart';

import '../../../mocks/announcement.mocks.dart';

void main() async {
  late MockAnnouncementService mockAnnouncementService;
  const name = "Ahmed";
  const announcementId = '123';
  const announcementContent = 'Test content';

  Future<void> setupWidget(WidgetTester tester) async {
    String fakeEmail = "test@twoaxis.org";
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
      permissions: [Permission.EDUCATOR],
    );

    var userCubit = UserCubit();
    userCubit.setUserModel(fakeUser);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => userCubit,
        child: const MaterialApp(home: AddAnnouncement(name: name)),
      ),
    );
  }

  setUp(() {
    mockAnnouncementService = MockAnnouncementService();
    resetMockitoState();
    GetIt.I.reset();
  });

  testWidgets("Successful add announcement", (WidgetTester tester) async {
    when(
      mockAnnouncementService.addAnnouncement(
        content: announcementContent,
        authorName: name,
      ),
    ).thenAnswer(
      (_) async => Announcement(
        id: announcementId,
        content: announcementContent,
        authorName: name,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    final textFieldFinder = find.byType(TextFormField);
    expect(textFieldFinder, findsOneWidget);
    await tester.enterText(textFieldFinder, announcementContent);
    await tester.pumpAndSettle();

    final buttonFinder = find.byType(ElevatedButton);
    expect(buttonFinder, findsOneWidget);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    verify(
      mockAnnouncementService.addAnnouncement(
        content: announcementContent,
        authorName: name,
      ),
    ).called(1);
    expect(find.byType(AddAnnouncement), findsNothing);
  });

  testWidgets("Add announcement shows error on failure", (
    WidgetTester tester,
  ) async {
    when(
      mockAnnouncementService.addAnnouncement(
        content: announcementContent,
        authorName: name,
      ),
    ).thenThrow(Exception('Test error'));

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    final textFieldFinder = find.byType(TextFormField);
    expect(textFieldFinder, findsOneWidget);
    await tester.enterText(textFieldFinder, announcementContent);
    await tester.pumpAndSettle();

    final buttonFinder = find.byType(ElevatedButton);
    expect(buttonFinder, findsOneWidget);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();
    verify(
      mockAnnouncementService.addAnnouncement(
        content: announcementContent,
        authorName: name,
      ),
    ).called(1);
    expect(find.text('sorry: Failed to add announcement'), findsOneWidget);
  });
}
