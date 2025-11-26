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
import 'package:yaspo_staff/ui/app/announcements/screen/announcements.dart';
import 'package:yaspo_staff/ui/app/announcements/widget/announcement_body.dart';

import '../../../mocks/announcement.mocks.dart';

void main() {
  late MockAnnouncementService mockAnnouncementService;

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
        child: const MaterialApp(home: Scaffold(body: AnnouncementScreen())),
      ),
    );
  }

  setUp(() {
    mockAnnouncementService = MockAnnouncementService();
    resetMockitoState();
    GetIt.I.reset();
  });

  testWidgets('AnnouncementScreen shows announcements from service', (
    WidgetTester tester,
  ) async {
    String id = '123';
    String content = 'Test content';
    String authorName = "Ahmed";
    String createdAt = DateTime.now().toIso8601String();

    when(mockAnnouncementService.getAnnouncements()).thenAnswer(
      (_) async => [
        Announcement(
          id: id,
          content: content,
          authorName: authorName,
          createdAt: createdAt,
        ),
      ],
    );

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(AnnouncementScreen), findsOneWidget);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AnnouncementBody &&
            widget.announcement.id == id &&
            widget.announcement.content == content &&
            widget.announcement.authorName == authorName,
      ),
      findsOneWidget,
    );

    verify(mockAnnouncementService.getAnnouncements()).called(1);
  });

  testWidgets('AnnouncementScreen shows no announcements when empty', (
    WidgetTester tester,
  ) async {
    when(
      mockAnnouncementService.getAnnouncements(),
    ).thenAnswer((_) async => []);

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(AnnouncementScreen), findsOneWidget);
    expect(find.text('No announcements available.'), findsOneWidget);

    verify(mockAnnouncementService.getAnnouncements()).called(1);
  });

  testWidgets('Should show error message when an exception occurs', (
    WidgetTester tester,
  ) async {
    when(
      mockAnnouncementService.getAnnouncements(),
    ).thenThrow(Exception('Test error'));

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(AnnouncementScreen), findsOneWidget);
    expect(
      find.text('Failed to load announcements. Please try again.'),
      findsOneWidget,
    );

    verify(mockAnnouncementService.getAnnouncements()).called(1);
  });

  testWidgets("Successful delete announcement", (WidgetTester tester) async {
    const announcementId = '123';

    when(mockAnnouncementService.getAnnouncements()).thenAnswer(
      (_) async => [
        Announcement(
          id: announcementId,
          content: "Hello world",
          authorName: "Ahmed",
          createdAt: "2025-11-20T12:48:18.972148Z",
        ),
      ],
    );

    when(
      mockAnnouncementService.deleteAnnouncement(
        announcementId: announcementId,
      ),
    ).thenAnswer((_) async {});

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key("$announcementId-options")));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key("$announcementId-delete")));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Announcement deleted successfully'), findsOneWidget);

    verify(
      mockAnnouncementService.deleteAnnouncement(
        announcementId: announcementId,
      ),
    ).called(1);
    verify(mockAnnouncementService.getAnnouncements()).called(1);
  });

  testWidgets('AnnouncementScreen shows error when delete announcement', (
    WidgetTester tester,
  ) async {
    const announcementId = '123';

    when(mockAnnouncementService.getAnnouncements()).thenAnswer(
      (_) async => [
        Announcement(
          id: announcementId,
          content: "Hello world",
          authorName: "Ahmed",
          createdAt: "2025-11-20T12:48:18.972148Z",
        ),
      ],
    );

    when(
      mockAnnouncementService.deleteAnnouncement(
        announcementId: announcementId,
      ),
    ).thenThrow(Exception('Test error'));

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key("$announcementId-options")));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key("$announcementId-delete")).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Sorry: Failed to delete announcement'), findsOneWidget);

    verify(
      mockAnnouncementService.deleteAnnouncement(
        announcementId: announcementId,
      ),
    ).called(1);
    verify(mockAnnouncementService.getAnnouncements()).called(1);
  });

  testWidgets(
    'Add announcement icon is hidden when user does not have EDUCATOR permission',
    (WidgetTester tester) async {
      String fakeEmail = "test@twoaxis.org";
      Tenant fakeTenant = Tenant(
        id: "test tenant Id",
        name: "test tenant name",
        type: TenantType.SINGLE_CLASS,
      );
      User fakeUserWithoutPermission = User(
        tenant: fakeTenant,
        name: 'test user name',
        email: fakeEmail,
        type: UserType.STAFF,
        id: '',
        permissions: [],
      );

      var userCubit = UserCubit();
      userCubit.setUserModel(fakeUserWithoutPermission);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => userCubit,
          child: const MaterialApp(home: Scaffold(body: AnnouncementScreen())),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add), findsNothing);
    },
  );
}
