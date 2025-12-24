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
import 'package:yaspo_staff/ui/common/input/primary_button.dart';

import '../../../mocks/announcement.mocks.dart';

void main() {
  late MockAnnouncementService mockAnnouncementService;

  const announcementId = '123';
  const announcementContent = 'Test content';
  const userName = 'test user name';

  Future<void> setupWidget(WidgetTester tester) async {
    final fakeTenant = Tenant(
      id: "test tenant Id",
      name: "test tenant name",
      type: TenantType.SINGLE_CLASS,
    );

    final fakeUser = User(
      tenant: fakeTenant,
      name: userName,
      email: "test@twoaxis.org",
      type: UserType.STAFF,
      id: '',
      permissions: [Permission.EDUCATOR],
    );

    final userCubit = UserCubit();
    userCubit.setUserModel(fakeUser);

    await tester.pumpWidget(
      BlocProvider.value(
        value: userCubit,
        child: const MaterialApp(home: AddAnnouncement()),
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
      mockAnnouncementService.addAnnouncement(name: userName, content: announcementContent),
    ).thenAnswer(
      (_) async => Announcement(
        id: announcementId,
        content: announcementContent,
        authorName: userName,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    final textFieldFinder = find.byKey(const Key('add_announcement_button'));
    expect(textFieldFinder, findsOneWidget);

    await tester.enterText(textFieldFinder, announcementContent);
    await tester.pump();

    final postButtonFinder = find.widgetWithText(PrimaryButton, 'Post Announcement');
    expect(postButtonFinder, findsOneWidget);

    await tester.tap(postButtonFinder);
    await tester.pumpAndSettle();

    verify(
      mockAnnouncementService.addAnnouncement(name: userName, content: announcementContent),
    ).called(1);
    expect(find.byType(AddAnnouncement), findsNothing);
  });

  testWidgets("Add announcement shows error on failure", (
    WidgetTester tester,
  ) async {
    when(
      mockAnnouncementService.addAnnouncement(name: userName, content: announcementContent),
    ).thenThrow(Exception('Test error'));

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add_announcement_button')),
      announcementContent,
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(PrimaryButton, 'Post Announcement'));
    await tester.pumpAndSettle();

    verify(
      mockAnnouncementService.addAnnouncement(name: userName, content: announcementContent),
    ).called(1);
    expect(find.text('sorry: Failed to add announcement'), findsOneWidget);
    expect(find.byType(AddAnnouncement), findsOneWidget);
  });
}
