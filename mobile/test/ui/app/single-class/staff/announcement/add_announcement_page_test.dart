import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/announcements/add_announcement_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';

import '../../../../../mocks/analytics.mocks.dart';
import '../../../../../mocks/announcement.mocks.dart';
import '../../../../../mocks/manual_offline_sync_mock.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';

void main() {
  late MockAnnouncementService mockAnnouncementService;
  late MockAnalyticsService mockAnalyticsService;

  const announcementId = '123';
  const announcementContent = 'Test content';
  const userName = 'test user name';

  Future<void> setupWidget(WidgetTester tester) async {
    var fakeTenant = Tenant(
      id: "test tenant Id",
      name: "test tenant name",
      type: TenantType.SINGLE_CLASS,
    );

    var fakeUser = User(
      tenant: fakeTenant,
      name: userName,
      email: "test@twoaxis.org",
      type: UserType.STAFF,
      id: '',
      permissions: [Permission.EDUCATOR],
    );

    var userCubit = UserCubit();
    userCubit.setUserModel(fakeUser);

    await tester.pumpWidget(
      BlocProvider.value(
        value: userCubit,
        child: const MaterialApp(home: AddAnnouncementScreen()),
      ),
    );
  }

  setUp(() {
    mockAnnouncementService = MockAnnouncementService();
    mockAnalyticsService = MockAnalyticsService();
    resetMockitoState();
    GetIt.I.reset();
  });

  testWidgets("Successful add announcement", (WidgetTester tester) async {
    when(
      mockAnnouncementService.addAnnouncement(userName, announcementContent),
    ).thenAnswer(
      (_) async => Announcement(
        id: announcementId,
        content: announcementContent,
        authorName: userName,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<OfflineSyncService>(MockOfflineSyncService());

    await setupWidget(tester);
    await tester.pumpAndSettle();

    var textFieldFinder = find.byKey(const Key('add_announcement_button'));
    expect(textFieldFinder, findsOneWidget);

    await tester.enterText(textFieldFinder, announcementContent);
    await tester.pump();

    var postButtonFinder = find.widgetWithText(
      PrimaryButton,
      'Post Announcement',
    );
    expect(postButtonFinder, findsOneWidget);

    await tester.tap(postButtonFinder);
    await tester.pumpAndSettle();

    verify(
      mockAnnouncementService.addAnnouncement(userName, announcementContent),
    ).called(1);
    expect(find.byType(AddAnnouncementScreen), findsNothing);
  });

  testWidgets("Add announcement shows error on failure", (
    WidgetTester tester,
  ) async {
    when(
      mockAnnouncementService.addAnnouncement(userName, announcementContent),
    ).thenThrow(Exception('Test error'));

    GetIt.I.registerSingleton<AnnouncementService>(mockAnnouncementService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);
    GetIt.I.registerSingleton<OfflineSyncService>(MockOfflineSyncService());

    await setupWidget(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add_announcement_button')),
      announcementContent,
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(PrimaryButton, 'Post Announcement'));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(
      mockAnnouncementService.addAnnouncement(userName, announcementContent),
    ).called(1);

    expect(find.text('Failed to add announcement'), findsOneWidget);
    expect(find.byType(AddAnnouncementScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Failed to add announcement'), findsNothing);
  });
}
